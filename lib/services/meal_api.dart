import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  Future<Map<String, dynamic>> _get(
    String endpoint, [
    Map<String, String>? query,
  ]) async {
    final url = Uri.parse('$baseUrl/$endpoint').replace(queryParameters: query);

    final response = await http.get(url).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception(
        'Server error (${response.statusCode}). Please try again.',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Unexpected response from recipe server.',
      );
    }

    return decoded;
  }

  // Convert API response into Meal objects.
  List<Meal> _parseMeals(dynamic raw) {
    if (raw == null) {
      return [];
    }

    if (raw is! List) {
      throw const FormatException(
        'Invalid meals response.',
      );
    }

    return raw
        .map(
          (item) => Meal.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  // Retrieve all meal categories.
  Future<List<Category>> fetchCategories() async {
    final data = await _get('categories.php');
    final raw = data['categories'];

    if (raw is! List) {
      throw const FormatException(
        'Invalid categories response.',
      );
    }

    return raw
        .map(
          (item) => Category.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  // Retrieve meals by category.
  Future<List<Meal>> fetchMealsByCategory(
    String category,
  ) async {
    final data = await _get(
      'filter.php',
      {'c': category},
    );

    return _parseMeals(data['meals']);
  }

  // Search meals by name.
  Future<List<Meal>> searchMeals(String text) async {
    final data = await _get(
      'search.php',
      {'s': text},
    );

    return _parseMeals(data['meals']);
  }

  // Retrieve complete recipe details.
  Future<Meal> fetchMealById(String id) async {
    final data = await _get(
      'lookup.php',
      {'i': id},
    );

    final meals = _parseMeals(data['meals']);

    if (meals.isEmpty) {
      throw Exception('Recipe not found.');
    }

    return meals.first;
  }

  // Retrieve a random recipe.
  Future<Meal> fetchRandomMeal() async {
    final data = await _get('random.php');
    final meals = _parseMeals(data['meals']);

    if (meals.isEmpty) {
      throw Exception('No random recipe found.');
    }

    return meals.first;
  }

  // Retrieve available cuisines.
  Future<List<String>> fetchAreas() async {
    final data = await _get(
      'list.php',
      {'a': 'list'},
    );

    final raw = data['meals'];

    if (raw is! List) {
      throw const FormatException(
        'Invalid areas response.',
      );
    }

    final areas = raw
        .map((item) => item['strArea'].toString().trim())
        .where((area) => area.isNotEmpty)
        .toSet()
        .toList();

    areas.sort();

    return areas;
  }

  // Retrieve meals by cuisine.
  Future<List<Meal>> fetchMealsByArea(
    String area,
  ) async {
    final selectedArea = area.trim();

    final data = await _get(
      'filter.php',
      {'a': selectedArea},
    );

    // Temporary debugging statements.
    // ignore: avoid_print
    print('Selected cuisine: $selectedArea');

    // ignore: avoid_print
    print('API response: $data');

    final meals = _parseMeals(data['meals']);

    // ignore: avoid_print
    print('Total meals found: ${meals.length}');

    return meals;
  }
}
