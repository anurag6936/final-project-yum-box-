# Yumbox

Yumbox is a Flutter recipe explorer app. You can browse meals by category, search for recipes, read the full recipe, and save favorites on the device. Recipe data comes from [TheMealDB](https://www.themealdb.com).

Final project for Mobile App Design (Flutter), semester 2026-2.

| | |
|---|---|
| **Student name** | ADHIKARI ANURAG |
| **Student ID** | 2024891054 |
| **App name** | Yumbox |
| **Flutter version** | Flutter 3.41.6 • channel stable • https://github.com/flutter/flutter.git |

## How to run

1. Install the Flutter SDK and start an Android or iOS emulator. The emulator needs internet access.
2. Clone the repository:
   ```
   git clone https://github.com/<username>/mobile-app-final-<student ID>.git
   cd mobile-app-final-<student ID>
   ```
3. Get the packages and run:
   ```
   flutter pub get
   flutter run
   ```

## Features

- **Home:** all meal categories in a grid, each with its image and name.
- **Meal list:** tap a category to see its meals, each with a thumbnail and name.
- **Meal detail:** image, name, category, area, ingredients with measures, and instructions.
- **Search:** search meals by name. A clear message appears when nothing is found.
- **Favorites:** the heart icon on the detail screen adds or removes a favorite. Favorites are saved with `shared_preferences`, so they are still there after a restart.
- **Bottom navigation bar:** Home, Search, Favorites.
- **Loading and error states:** a loading indicator while data loads. If loading fails, a readable error message and a Retry button appear.
- **About screen:** my name, student ID and photo (the info icon on Home).

## Optional extensions implemented

- [x] Random Meal button (the "Random meal" button on Home)
- [x] Filtering meals by area (the globe icon on Home, then pick a country)
- [x] Dark mode switch (the moon/sun icon on Home; the choice is saved)
- [x] Open the recipe video on YouTube (`url_launcher`)
- [x] Pull-to-refresh on the categories, meal list and favorites screens

## Screenshots

| Home | Meal detail | Search | Favorites |
|---|---|---|---|
| ![Home](screenshots/home.png) | ![Detail](screenshots/detail.png) | ![Search](screenshots/search.png) | ![Favorites](screenshots/favorites.png) |

## Project structure

```
lib/
  main.dart                  App, theme, dark mode, bottom navigation bar
  app_info.dart              App name, my name, student ID, photo path
  models/
    category.dart            Category model + fromJson
    meal.dart                Meal model + fromJson (ingredients 1..20) + toJson
  services/
    meal_api.dart            All TheMealDB API calls (http)
    favorites_storage.dart   Save/load favorites (shared_preferences)
    settings_storage.dart    Save/load dark mode setting
  screens/
    home_screen.dart         Category grid
    meal_list_screen.dart    Meals in a category or area
    meal_detail_screen.dart  Full recipe + favorite heart + YouTube
    search_screen.dart       Search by name
    favorites_screen.dart    Saved meals
    area_list_screen.dart    List of countries (bonus)
    about_screen.dart        About me
  widgets/
    meal_card.dart           One meal row (thumbnail + name)
    category_card.dart       One category tile
    error_view.dart          Error message + Retry button
```

## Packages

- `http`: API requests
- `shared_preferences`: store favorites and the dark mode setting
- `url_launcher`: open YouTube videos
