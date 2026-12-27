#!/usr/bin/env python3
import asyncio
import json
import os
import random
import shlex
import subprocess
import sys
from typing import Literal

import pydantic

from google.antigravity import Agent, LocalAgentConfig
from google.antigravity.hooks import hooks, policy
from google.antigravity import types


class Finding(pydantic.BaseModel):
    file: str
    line: int
    severity: Literal["critical", "high", "medium", "low"] = pydantic.Field(
        description=(
            "critical: blocks merge (broken functionality, data loss, vulnerability). "
            "high: required change with serious user impact. "
            "medium: any other required change. "
            "low: optional suggestion, nit or FYI."
        )
    )
    category: str
    description: str
    proposed_fix: str = ""


class ReviewResult(pydantic.BaseModel):
    findings: list[Finding]


SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
OUTPUT_FILE = "code_review.md"
# The branch to compare against. CI checkouts have no local `main`, so they set e.g. origin/main.
BASE_REF = os.environ.get("BASE_REF") or "main"
RULES_FILE = os.path.join(SCRIPT_DIR, "review_rules.md")

# Tried in order. If one model is overloaded, the next one is used.
# Override with e.g. REVIEW_MODELS="gemini-3.8-flash,gemini-3.6-flash"
MODELS = [
    m.strip()
    for m in (
        os.environ.get("REVIEW_MODELS")
        or "gemini-4-hydrogen,gemini-3.8-flash,gemini-3.6-flash,gemini-3.5-flash-lite"
    ).split(",")
    if m.strip()
]
ATTEMPTS_PER_MODEL = 3
BASE_DELAY_SECONDS = 10
# A small review can take 10 minutes, so leave some room before giving up on a model.
ATTEMPT_TIMEOUT_SECONDS = 15 * 60
TOTAL_TIMEOUT_SECONDS = 25 * 60
INCOMPLETE_REVIEW_MESSAGE = "The model did not return a complete review"
TRANSIENT_ERROR_MARKERS = (
    "503",
    "429",
    "UNAVAILABLE",
    "RESOURCE_EXHAUSTED",
    "high demand",
    # After a 503 mid-review the SDK resumes the broken turn, which the API rejects
    # with this 400. The original 503 is only logged, so match the follow-up error.
    "ending with a model turn",
    INCOMPLETE_REVIEW_MESSAGE,
)
AGENT_ERRORS = (types.AntigravityExecutionError, types.AntigravityConnectionError)

# Only subcommands that cannot change the repository.
ALLOWED_GIT_SUBCOMMANDS = {
    "blame", "diff", "log", "ls-files", "merge-base", "rev-parse", "show", "status",
}
# Rejected even inside quotes: simpler and safer than emulating shell quoting.
SHELL_METACHARACTERS = set(";&|<>`$()\\\n\r")

review_policies = [
    policy.deny_all(),
    policy.allow("view_file"),
    policy.allow("list_directory"),
    policy.allow("search_directory"),
    policy.allow("find_file"),
    policy.allow("run_command"),
    policy.allow("finish"),
]

@hooks.post_tool_call
async def log_tool_results(data: types.ToolResult):
    result_str = str(data.result) if data.result else ""
    preview = result_str[:200] + "..." if len(result_str) > 200 else result_str
    print(f"[audit] tool={data.name} result_len={len(result_str)} error={data.error} preview={preview}", flush=True)

def git_command_error(cmd: str) -> str | None:
    """Returns why a command is not allowed, or None if it is a read-only git command."""
    if SHELL_METACHARACTERS & set(cmd):
        return "Shell operators, substitutions and escapes are not allowed."
    try:
        args = shlex.split(cmd)
    except ValueError as e:
        return f"Could not parse the command: {e}."
    if not args or args[0] != "git":
        return "Only git commands are allowed."

    args = args[1:]
    while args and args[0] in ("--no-pager", "-C"):
        args = args[2:] if args[0] == "-C" else args[1:]
    if not args or args[0] not in ALLOWED_GIT_SUBCOMMANDS:
        return f"Only these git subcommands are allowed: {', '.join(sorted(ALLOWED_GIT_SUBCOMMANDS))}."

    for arg in args[1:]:
        # Git accepts abbreviated options, so --outp=file also writes a file.
        option = arg.split("=", 1)[0]
        if len(option) > 2 and "--output".startswith(option):
            return "Writing output to a file is not allowed."
    return None


@hooks.pre_tool_call_decide
async def enforce_safe_tools(data: types.ToolCall) -> types.HookResult:
    print(f"[audit] calling tool={data.name} args_keys={list(data.args.keys())}", flush=True)

    if data.name == "run_command":
        cmd = str(data.args.get("CommandLine", ""))
        error = git_command_error(cmd)
        if error:
            print(f"[audit] blocked command: {cmd}", flush=True)
            return types.HookResult(allow=False, message=f"{error} Blocked: {cmd}")
    return types.HookResult(allow=True)

def is_transient(error: Exception) -> bool:
    return any(marker in str(error) for marker in TRANSIENT_ERROR_MARKERS)


async def review_code_with_retry(target_dir: str) -> dict:
    """Runs the review, retrying with backoff and then falling back to other models."""
    loop = asyncio.get_running_loop()
    deadline = loop.time() + TOTAL_TIMEOUT_SECONDS
    last_error = None
    for model in MODELS:
        for attempt in range(1, ATTEMPTS_PER_MODEL + 1):
            timeout = min(ATTEMPT_TIMEOUT_SECONDS, deadline - loop.time())
            if timeout <= 0:
                print("[review] total time limit reached", flush=True)
                raise last_error
            try:
                print(f"[review] model={model} attempt={attempt}/{ATTEMPTS_PER_MODEL}", flush=True)
                async with asyncio.timeout(timeout):
                    return await review_code(target_dir, model)
            except TimeoutError:
                last_error = types.AntigravityExecutionError(f"{model} timed out after {timeout:.0f}s")
                print(f"[review] {last_error}", flush=True)
                break  # A slow model is likely to stay slow, so try the next one.
            except AGENT_ERRORS as e:
                if not is_transient(e):
                    raise
                last_error = e
                print(f"[review] {model} failed: {e}", flush=True)
                if attempt < ATTEMPTS_PER_MODEL:
                    delay = BASE_DELAY_SECONDS * 2 ** (attempt - 1) + random.uniform(0, 3)
                    print(f"[review] retrying in {delay:.0f}s", flush=True)
                    await asyncio.sleep(delay)
    raise last_error


def check_base_ref(target_dir: str) -> None:
    """Exits if there is nothing to compare against, so a failed diff can't pass as a clean review."""
    result = subprocess.run(
        ["git", "-C", target_dir, "merge-base", BASE_REF, "HEAD"], capture_output=True, text=True
    )
    if result.returncode != 0:
        reason = result.stderr.strip() or "no common history"
        sys.exit(f"Review failed, can't compare HEAD with {BASE_REF}: {reason}")


def parse_review(data: object, final_text: str) -> dict:
    """Returns the validated findings. Raises if the review is missing or cut off."""
    if not data:
        # Some models answer with JSON text instead of a structured result.
        try:
            data = json.loads(final_text)
        except json.JSONDecodeError:
            raise types.AntigravityExecutionError(INCOMPLETE_REVIEW_MESSAGE) from None
    if isinstance(data, list):
        data = {"findings": data}
    try:
        return ReviewResult.model_validate(data).model_dump()
    except pydantic.ValidationError as e:
        raise types.AntigravityExecutionError(f"{INCOMPLETE_REVIEW_MESSAGE}: {e}") from e


async def review_code(target_dir: str, model: str) -> dict:
    prompt = f"""Run `git diff {BASE_REF}...HEAD -- ':!.github' ':!ReviewAgent' ':!*.pbxproj' ':!*.xcassets' ':!*Package.resolved'` in {target_dir} to get the changes on this branch.
Review ONLY the changed code for bugs, code quality issues and security vulnerabilities.
Read the surrounding files when the diff alone is not enough.
"""

    with open(RULES_FILE, encoding="utf-8") as f:
        rules = f.read()

    config_kwargs = dict(
        model=model,
        system_instructions=(
            "You are a code review agent. "
            "You review code diffs for bugs, code quality issues and vulnerabilities, following the review rules below. "
            "You can run git commands to inspect the diff. "
            "You NEVER modify files.\n\n"
            f"{rules}"
        ),
        response_schema=ReviewResult,
        policies=review_policies,
        hooks=[log_tool_results, enforce_safe_tools],
    )

    if os.environ.get("GEMINI_API_KEY"):
        config_kwargs["api_key"] = os.environ["GEMINI_API_KEY"]
    else:
        config_kwargs["vertex"] = True
        config_kwargs["project"] = os.environ.get("GOOGLE_CLOUD_PROJECT")
        config_kwargs["location"] = os.environ.get("GOOGLE_CLOUD_LOCATION", "global")

    config = LocalAgentConfig(**config_kwargs)

    async with Agent(config) as agent:
        response = await agent.chat(prompt)

        last_step = -1
        final_text_chunks = []
        async for chunk in response.chunks:
            if isinstance(chunk, types.ToolCall):
                final_text_chunks.clear()
            if hasattr(chunk, "text") and hasattr(chunk, "step_index"):
                if chunk.step_index != last_step:
                    final_text_chunks.clear()
                    last_step = chunk.step_index
                final_text_chunks.append(chunk.text)

        final_text = "".join(final_text_chunks)
        if final_text:
            print(final_text)

        data = await response.structured_output()

    return parse_review(data, final_text)


SEVERITY_EMOJI = {"critical": "🔴", "high": "🟠", "medium": "🟡", "low": "🔵"}

def format_markdown(result: dict) -> str:
    findings = result.get("findings", [])
    if not findings:
        return "## AI Code Review\n\nNo issues found.\n"
    lines = ["## AI Code Review\n"]
    for f in findings:
        emoji = SEVERITY_EMOJI.get(f.get("severity", "").lower(), "⚪")
        lines.append(f"### {emoji} [{f.get('severity', 'unknown').upper()}] {f.get('category', '')}\n")
        lines.append(f"**{f.get('file', '')}:{f.get('line', '')}**\n")
        lines.append(f"{f.get('description', '')}\n")
        proposed_fix = f.get('proposed_fix', '')
        if proposed_fix:
            lines.append(f"**Proposed fix:** {proposed_fix}\n")
    lines.append("---\n*Powered by Antigravity SDK*")
    return "\n".join(lines)


if __name__ == "__main__":
    target = sys.argv[1] if len(sys.argv) > 1 else "."
    # Remove the previous report so it can't be mistaken for this run's result.
    if os.path.exists(OUTPUT_FILE):
        os.remove(OUTPUT_FILE)
    check_base_ref(target)
    try:
        result = asyncio.run(review_code_with_retry(target))
    except (*AGENT_ERRORS, types.AntigravityValidationError) as e:
        sys.exit(f"Review failed, no report was written: {e}")
    markdown = format_markdown(result)
    with open(OUTPUT_FILE, "w") as f:
        f.write(markdown)
    print(f"Review written to {OUTPUT_FILE}")
    print(json.dumps(result, indent=2))
