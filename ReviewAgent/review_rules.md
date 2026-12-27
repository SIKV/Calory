# Review rules

Calory is an offline iOS calorie tracker: Swift, SwiftUI, SwiftData.

## How to review

- Report only problems this change introduces or makes worse. Skip existing ones.
- Before reporting, check the callers, guards and tests that could rule the problem out. Drop it if they do.
- For each finding, say what goes wrong for the user and when.
- Report each problem once, most serious first.
- No findings is a valid result. Never invent one.
- Skip formatting, naming taste and praise. Don't suggest abstractions the change doesn't need.

## What to look for

**Correctness**
- Mixed-up nutrients (protein, fat, carbs, kcal, grams), or per-100 g values used as totals.
- Division by zero and empty lists.
- Math on formatted text. `*UiModel` strings are for display only; calculate from `Food` or `Nutrients`.
- Number input must accept both `12.5` and `12,5`.

**Days and dates**
- The app's day starts at `dayStartHour`, not midnight. Decide which day an entry belongs to with `LogicalDay`, never `startOfDay` or `isDateInToday`.
- Watch for time zones, clock changes, and screens left open when the day changes.

**Data**
- `FoodModel` changes must open existing users' data. A new property needs a default value or a migration; a failure here crashes the app at launch.
- A new `Food` field must be mapped in both directions in `FoodModel`.

**Errors**
- Failed user actions must show an error. No empty `catch`, and no `try?` that hides a failure.
- Don't close a screen as if a save worked when it failed.

**Concurrency**
- Types are `@MainActor` by default. Database work stays in the `SwiftDataFoodRepository` actor.
- Pass `Food` between actors, never `FoodModel`.
- Long-running tasks and streams must stop when their screen goes away.

**App conventions**
- Views show state; logic belongs in the view model. Navigation goes through `Router`.
- User-facing text comes from `Localizable.xcstrings`, not string literals (previews are fine).
- New SF Symbols go in `String+Icons.swift` and in `allIcons`, which a test checks.
- No analytics, tracking or network calls that send user data. `PRIVACY.md` promises this.

**Tests**
- Ask for a test only when changed logic could break unnoticed, such as dates, totals or parsing. Not for simple views.
