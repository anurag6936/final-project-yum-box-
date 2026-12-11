import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

/// All calls to TheMealDB API are in this class.
/// Widgets never call http directly; they call these methods.
class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  /// Sends a GET request and returns the decoded JSON.
  /// Throws an Exception with a readable message if something goes wrong.
  Future<Map<String, dynamic>> _getJson(String path) async {
    final http.Response response;
    try {
      response = await http
          .get(Uri.parse('$baseUrl$path'))
          .timeout(const Duration(seconds: 15));
    } catch (e) {
      // No internet, server not reachable, or the request took too long.
      throw Exception(
          'Could not connect to the server. Please check your internet connection.');
    }

    if (response.statusCode != 200) {
      throw Exception('The server returned an error (${response.statusCode}).');
    }
    return jsonDecode(response.body);
  }

  /// Home screen: all categories.
  Future<List<Category>> fetchCategories() async {
    final data = await _getJson('/categories.php');
    final List? list = data['categories'];
    if (list == null) return [];
    return list.map((json) => Category.fromJson(json)).toList();
  }

  /// Meal list screen: meals in one category (only id, name, image).
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final data =
        await _getJson('/filter.php?c=${Uri.encodeComponent(category)}');
    return _mealsFrom(data);
  }

  /// Bonus: meals from one area (country), e.g. "Italian".
  Future<List<Meal>> fetchMealsByArea(String area) async {
    final data = await _getJson('/filter.php?a=${Uri.encodeComponent(area)}');
    return _mealsFrom(data);
  }

  /// Bonus: the list of all area names.
  Future<List<String>> fetchAreas() async {
    final data = await _getJson('/list.php?a=list');
    final List? list = data['meals'];
    if (list == null) return [];
    return list.map((json) => json['strArea'].toString()).toList();
  }

  /// Search screen: meals whose name matches the text.
  Future<List<Meal>> searchMeals(String query) async {
    final data = await _getJson('/search.php?s=${Uri.encodeComponent(query)}');
    return _mealsFrom(data);
  }

  /// Detail screen: the full recipe of one meal.
  Future<Meal> fetchMealDetail(String id) async {
    final data = await _getJson('/lookup.php?i=$id');
    final meals = _mealsFrom(data);
    if (meals.isEmpty) {
      throw Exception('This recipe could not be found.');
    }
    return meals.first;
  }

  /// Bonus: one random meal (full recipe).
  Future<Meal> fetchRandomMeal() async {
    final data = await _getJson('/random.php');
    final meals = _mealsFrom(data);
    if (meals.isEmpty) {
      throw Exception('No random recipe was returned.');
    }
    return meals.first;
  }

  /// IMPORTANT: when nothing is found the API returns {"meals": null},
  /// not an empty list. We check for null so the app does not crash.
  List<Meal> _mealsFrom(Map<String, dynamic> data) {
    final List? list = data['meals'];
    if (list == null) return [];
    return list.map((json) => Meal.fromJson(json)).toList();
  }
}
