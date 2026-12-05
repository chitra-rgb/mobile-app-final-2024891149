# Tasty Trails — Recipe Explorer App

Flutter final project for Mobile App Design, Semester 2026-2.

**Student name:** [Dangaura Tharu Chitra]  
**Student ID:** [2024891149]  
**Flutter version:** [PASTE FIRST LINE OF `flutter --version`]

## Features

- Home: category image grid from TheMealDB
- Meal list: recipes for the selected category
- Meal details: name, image, category, area, ingredients and instructions
- Search: recipe search, including no-results message
- Favorites: heart to save/remove meals; IDs persist via shared_preferences
- Bottom navigation: Home, Search, Favorites
- Loading spinner, readable errors and Retry button; image fallback
- About dialog with name, student ID and photo placeholder (replace before submitting)

## API

Uses TheMealDB's educational test key `1` with the `http` package:
`categories.php`, `filter.php?c=...`, `lookup.php?i=...`, `search.php?s=...`.
No signup or API secret is needed.

## Run the app

**First-time project assembly:** See [SETUP.md](SETUP.md); platform scaffolding must be generated once before submitting.
Once the full project is committed, a new clone runs with:

```bash
flutter pub get
flutter run
```

Test on an Android/iOS emulator with internet. For release Android builds,
include the INTERNET permission in `AndroidManifest.xml`.

## Code organization

- `lib/models`: typed Category and Meal models, plus fromJson parsing
- `lib/services/meal_api.dart`: all HTTP requests and responses
- `lib/services/favorites_storage.dart`: persistent favorite IDs
- `lib/screens`: category grid, filtered list, detail, search, favorites
- `lib/widgets`: shared cards, image fallback, loading/error messages
- `lib/main.dart`: app theme, three-tab shell, shared favorite state, About dialog

## Screenshots — required before submission

After you run the app on your emulator, capture at least three actual screenshots
and save as `screenshots/home.png`, `screenshots/detail.png`,
`screenshots/favorites.png`. Add them here:

- Home screen: `screenshots/home.png`
- Detail screen: `screenshots/detail.png`
- Favorites screen: `screenshots/favorites.png`

## Optional extensions

- Pull-to-refresh on categories, category lists and favorites.

## Testing checklist

1. Verify categories and images load.
2. Select a category, select a meal, check ingredient measures.
3. Search `chicken`, then search nonsense text for no results.
4. Save a recipe, restart the app, and open Favorites to verify persistence.
5. Remove that recipe from Favorites via the detail screen.
6. Turn off emulator internet and check Retry behavior on load/search.
7. Check the About dialog displays your real details and photo.
8. Clone the GitHub repository into a different folder and run it.

**Deadline:** 12 December 2026. Make at least 10 meaningful commits as you
work through and customise the project. Do not fabricate commit history.
