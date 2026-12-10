# Recipe Explorer

## Student Information

- **Student Name:** Dangaura Tharu Chitra
- **Student ID:** 2024891149
- **App Name:** Chitra's Kitchen
- **Course:** Mobile App Design (Flutter)
- **Semester:** 2026-2
- **Flutter Version:** Flutter 3.50.0 • channel stable • https://github.com/flutter/flutter.git
- **Dart Version:** 3.14.0

## Project Description

Chitra's Kitchen is a Flutter mobile application that allows users to explore different meal categories, search for recipes, view cooking instructions and save their favorite meals.

The application retrieves recipe information from TheMealDB API and uses shared_preferences to store favorite meal IDs locally.

## Main Features

- Browse meal categories in a grid.
- View meals by category in a vertical list.
- View meal images, ingredients, measurements and cooking instructions.
- Search for meals by name.
- Add and remove favorite meals.
- Save favorites after restarting the application.
- Navigate between Home, Search and Favorites.
- Display loading indicators and error messages with Retry buttons.
- About dialog with student name, ID and profile photo.
- Custom application theme.


## Optional Extensions

- Pull-to-refresh on the Home, Meal List and Favorites screens.
- Random Meal button for discovering random recipes.
- Light and Dark Mode switching using a theme toggle button.
- Filter meals by country or cuisine using a dropdown menu.
- Display a friendly message when no recipes are available for the selected cuisine.
- YouTube recipe videos using url_launcher.

## Technologies Used

- Flutter
- Dart
- material_ui
- HTTP package
- shared_preferences
- TheMealDB REST API

## How to Run the Application

1. Install Flutter and Android Studio.
2. Clone the GitHub repository.
3. Open the project folder in VS Code or Android Studio.
4. Run `flutter pub get`.
5. Start an Android emulator.
6. Run `flutter run`.

An internet connection is required to retrieve meal information.

## Screenshots

### Home Screen

![Home Screen](screenshots/home.png)

### Meal Detail Screen

![Meal Detail Screen](screenshots/detail.png)

### Favorites Screen

![Favorites Screen](screenshots/favorites.png)

## Project Structure

- `lib/models/` — Category and Meal models.
- `lib/services/` — API requests and favorites storage.
- `lib/screens/` — Application screens.
- `lib/widgets/` — Reusable widgets.
- `lib/main.dart` — Application theme, navigation and state management.
- `assets/` — Student profile photo.
- `screenshots/` — Application screenshots.
- `test/` — Unit tests.

## API Endpoints

Base URL: https://www.themealdb.com/api/json/v1/1

- `/categories.php` — Retrieve meal categories.
- `/filter.php?c=category` — Retrieve meals by category.
- `/lookup.php?i=mealId` — Retrieve full recipe details.
- `/search.php?s=mealName` — Search meals by name.
- `/random.php` — Retrieve a random recipe.

## Testing

Run `flutter analyze` to check the source code.

Run `flutter test` to execute unit tests.