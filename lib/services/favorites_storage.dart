import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

/// Saves favorite meals on the device with shared_preferences,
/// so they are still there after the app is closed and opened again.
///
/// shared_preferences can only store simple values (String, int, bool,
/// `List<String>`...). So each Meal is turned into a JSON string, and we
/// store a `List<String>` under one key.
class FavoritesStorage {
  static const String _key = 'favorite_meals';

  /// Reads all saved favorites.
  Future<List<Meal>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> saved = prefs.getStringList(_key) ?? [];
    return saved.map((text) => Meal.fromJson(jsonDecode(text))).toList();
  }

  /// Writes the whole list of favorites.
  Future<void> _saveFavorites(List<Meal> meals) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> toSave =
        meals.map((meal) => jsonEncode(meal.toJson())).toList();
    await prefs.setStringList(_key, toSave);
  }

  Future<bool> isFavorite(String mealId) async {
    final favorites = await loadFavorites();
    return favorites.any((meal) => meal.id == mealId);
  }

  /// Adds the meal if it is not a favorite, removes it if it is.
  /// Returns true if the meal is a favorite after the change.
  Future<bool> toggleFavorite(Meal meal) async {
    final favorites = await loadFavorites();
    final alreadySaved = favorites.any((m) => m.id == meal.id);

    if (alreadySaved) {
      favorites.removeWhere((m) => m.id == meal.id);
    } else {
      favorites.add(meal);
    }
    await _saveFavorites(favorites);
    return !alreadySaved;
  }

  Future<void> removeFavorite(String mealId) async {
    final favorites = await loadFavorites();
    favorites.removeWhere((m) => m.id == mealId);
    await _saveFavorites(favorites);
  }
}
