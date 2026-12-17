# PocketBudget

An expense tracker for students: note each expense and see where the money goes this month.
It works offline, and all the data stays on the phone.

Flutter mini-project, GLSI 3, subject 7. Individual work.

| Expenses | Summary | Detail | Form | Dark mode |
|---|---|---|---|---|
| ![Expenses](docs/expenses.jpg) | ![Summary](docs/summary.jpg) | ![Detail](docs/detail.jpg) | ![Form](docs/form.jpg) | ![Dark mode](docs/dark.jpg) |

## Features

- Expenses of the month grouped by day, with the monthly total
- Add, edit and delete an expense (swipe or button), with Undo
- Amount validation, date picker, 7 categories with icons
- Previous and next month
- Summary by category with a pie chart
- Monthly budget, with a warning when 80 % is spent
- Light and dark themes

## Run the app

You need Flutter 3.50 or newer.

```bash
flutter pub get
flutter run
```

Run the tests with `flutter test`, and build the APK with `flutter build apk --release`.
GitHub Actions does both on each push: the APK is in the "Artifacts" of the run.

## Structure

```
lib/
  models/      Expense, ExpenseCategory, BudgetStatus
  services/    StorageService: reads and writes shared_preferences
  providers/   ExpenseProvider, SettingsProvider: state and logic
  screens/     home (navigation bar), expenses, detail, form, summary, settings
  widgets/     month header, expense tile, pie chart, empty and error messages
  utils/       format and check the amounts
```

A screen calls a provider, the provider changes its data and calls the service to save it,
then `notifyListeners()` redraws the screens that watch it.

Two choices:

- Amounts are stored in millimes as `int` (12.500 DT = 12500), because `double` makes rounding errors.
- The pie chart is drawn with `CustomPainter`, so no chart package is needed.

## Packages

| Package | Use |
|---|---|
| `provider` | state management |
| `shared_preferences` | local storage (JSON) |
| `intl` | dates and amounts |

`material_ui` is the Material library of Flutter, added by `flutter create`.
