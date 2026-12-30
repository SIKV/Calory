<div align="center">

<img src=".github/assets/app-icon.png" width="128" alt="Calory app icon">

# Calory

A simple daily calorie counter for iOS.

[![TestFlight](https://img.shields.io/badge/Download_on-TestFlight-0D96F6?style=for-the-badge&logo=apple&logoColor=white)](https://testflight.apple.com/join/Q66HmJBk)

[![Tests](https://img.shields.io/github/actions/workflow/status/SIKV/Calory/tests.yml?branch=main&label=Tests&style=for-the-badge)](https://github.com/SIKV/Calory/actions/workflows/tests.yml)
[![Lint](https://img.shields.io/github/actions/workflow/status/SIKV/Calory/lint.yml?branch=main&label=Lint&style=for-the-badge)](https://github.com/SIKV/Calory/actions/workflows/lint.yml)

</div>

<div align="center">

Enter what you ate and Calory adds up the day's calories, protein, fat and carbs.<br>
That's it. No account, no tracking: your data [stays on your device](PRIVACY.md).

<img src=".github/assets/screenshot-today.webp" width="250" alt="Today screen with the day's calories, macro chart and food entries">
<img src=".github/assets/screenshot-add-food.webp" width="250" alt="Add Food screen with weight eaten and nutrition per 100 g">

<br>
Built with SwiftUI and SwiftData.

</div>

## Architecture

MVVM with a repository layer. Dependencies are created once in `AppDependencies` and passed in through initializers.

| Folder | What's inside |
| --- | --- |
| `App` | App entry point and dependencies |
| `Features` | Screens with their views and view models |
| `Domain` | Models and the repository protocol |
| `Persistence` | SwiftData storage and app settings |
| `Router` | Navigation and sheets |
| `Shared` | Spacing, icons and common helpers |

## AI teammates

- **`@claude`**: mention it in an issue or PR comment with a request. From an issue, it can write the code and open a PR.
- **`/ai-review`**: comment this on a PR to get a code review from Gemini. The comment must contain only the command. See [ReviewAgent](ReviewAgent/README.md) for details.

Both are for maintainers only.

## Contributors

| Who | Role |
| --- | --- |
| [SIKV](https://github.com/SIKV) | Senior Software Engineer (Founder) |
| Claude | Senior Software Engineer (1st Hire) |
| Gemini | Senior Software Engineer (2nd Hire, Code Reviewer) |

## License

Copyright 2026 SIKV. Licensed under the [Apache License 2.0](LICENSE). If you redistribute Calory or a modified version of it, you must keep the credit in [NOTICE](NOTICE).
