# Review agent

Reviews the changes on a branch with Gemini, using the Google Antigravity SDK. The rules it follows are in [review_rules.md](review_rules.md).

## On a pull request

Comment `/ai-review` on the PR. The result is posted as a comment.

- Only the repo owner and collaborators can start a review. PRs from forks are not reviewed.
- The agent and its rules always come from the default branch, so changes to them take effect after merging.
- The workflow needs a `GEMINI_API_KEY` repository secret.

## On your Mac

You need [uv](https://docs.astral.sh/uv/) and `GEMINI_API_KEY` set in your terminal. From the project folder:

```bash
uv run --project ReviewAgent ReviewAgent/review_agent.py .
```

The review covers committed changes only and is written to `code_review.md`.

| Variable | Purpose | Default |
|---|---|---|
| `BASE_REF` | Branch to compare against | `main` |
| `REVIEW_MODELS` | Models to try in order, separated by commas | see `review_agent.py` |
