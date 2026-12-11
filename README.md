# Daily Meal Planner

A clean, offline-first Android Meal Planner application built with **Flutter**, **Dart**, **Material 3 UI**, **SQLite (`sqflite`)**, and **Shared Preferences**.

No backend, API keys, Firebase, or paid services required — all planned meals and grocery items are stored locally on your device.

## Features

- **Home Screen**
  - Time-aware welcome banner and today's date
  - Today's Meal Summary card with meal counts across Breakfast, Lunch, Dinner, and Snacks
  - Dedicated Breakfast, Lunch, and Dinner sections with quick add, edit, and delete actions
- **Meal Planner**
  - Add, edit, and delete meals
  - Pick meal category (`Breakfast`, `Lunch`, `Dinner`, `Snack`)
  - Select any date via calendar picker or Today/Tomorrow shortcuts
  - Enter meal name and optional description/notes
  - Filter planned meals by category
- **Weekly Planner**
  - Monday-to-Sunday 7-day planner strip with per-day meal count badges
  - Navigate between days and switch across weeks (`Previous Week`, `This Week`, `Next Week`)
  - Add, edit, and delete meals directly for any selected day
- **Recipes**
  - 10 built-in sample food recipes spanning Breakfast, Lunch, Dinner, and Snacks
  - Real-time search by recipe title, description, category, or ingredient
  - Detailed view with ingredients list, step-by-step preparation instructions, one-tap **Add to List**, and **Plan Meal**
- **Shopping List**
  - Add grocery items with optional quantity/notes
  - Check off purchased items (persisted in SQLite)
  - Delete individual items or clear all purchased items
- **Settings**
  - Light and Dark theme toggle persisted via `shared_preferences`
  - Local SQLite storage summary and application details

## Screenshots

| Home | Meal Planner | Weekly Planner |
| :---: | :---: | :---: |
| ![Home Screen](screenshots/home_screen.png) | ![Meal Planner Screen](screenshots/meal_planner_screen.png) | ![Weekly Planner Screen](screenshots/weekly_planner_screen.png) |

| Recipes | Shopping List | Settings |
| :---: | :---: | :---: |
| ![Recipes Screen](screenshots/recipes_screen.png) | ![Shopping List Screen](screenshots/shopping_list_screen.png) | ![Settings Screen](screenshots/settings_screen.png) |

## APK Download (Android)

1. Open the [**Daily Meal Planner v1.0** GitHub Release](https://github.com/dasariajaydeepak9121/Flutter-project/releases/tag/v1.0.0).
2. Download the attached `app-release.apk` file directly:
   `https://github.com/dasariajaydeepak9121/Flutter-project/releases/download/v1.0.0/app-release.apk`
3. On your Android device, open the downloaded APK and allow installation from your browser/file manager when prompted.

## Local Development & Installation

### Prerequisites
- Flutter SDK (stable channel)
- Android SDK / Android Studio (for Android builds)

### Steps
```bash
git clone https://github.com/dasariajaydeepak9121/Flutter-project.git
cd Flutter-project
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

The release APK will be generated at:
```
build/app/outputs/flutter-apk/app-release.apk
```

## Project Structure

```
lib/
├── main.dart
├── data/
│   └── sample_recipes.dart
├── database/
│   └── database_helper.dart
├── models/
│   ├── meal.dart
│   ├── recipe.dart
│   └── shopping_item.dart
├── screens/
│   ├── home_screen.dart
│   ├── main_shell.dart
│   ├── meal_planner_screen.dart
│   ├── recipe_detail_screen.dart
│   ├── recipes_screen.dart
│   ├── settings_screen.dart
│   ├── shopping_list_screen.dart
│   └── weekly_planner_screen.dart
├── services/
│   └── preferences_service.dart
├── theme/
│   └── app_theme.dart
└── widgets/
    ├── confirm_delete_dialog.dart
    ├── empty_state_card.dart
    ├── meal_card.dart
    └── meal_form_sheet.dart
```

## Automated Builds

Every push to the `main` branch triggers the GitHub Actions workflow (`.github/workflows/build-apk.yml`), which runs `flutter analyze`, `flutter test`, and `flutter build apk --release`, uploading the built APK as a workflow artifact.
