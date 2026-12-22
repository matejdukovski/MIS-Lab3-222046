import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category_model.dart';
import '../models/meal_model.dart';
import '../models/recipe_model.dart';

class ApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Category>> getCategories() async {
    final data = await _get('categories.php');
    return _toList(data['categories']).map(Category.fromJson).toList();
  }

  Future<List<Meal>> getMealsByCategory(String category) async {
    final data = await _get('filter.php', {'c': category});
    return _toList(data['meals']).map(Meal.fromJson).toList();
  }

  /// The search endpoint looks through all meals, so the results
  /// are filtered to keep only those from the selected category.
  Future<List<Meal>> searchMeals(String query, String category) async {
    final data = await _get('search.php', {'s': query});
    return _toList(data['meals'])
        .where((json) => json['strCategory'] == category)
        .map(Meal.fromJson)
        .toList();
  }

  Future<Recipe> getRecipe(String id) async {
    return _toRecipe(await _get('lookup.php', {'i': id}));
  }

  Future<Recipe> getRandomRecipe() async {
    return _toRecipe(await _get('random.php'));
  }

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String>? params,
  ]) async {
    final uri = Uri.parse('$_baseUrl/$path').replace(queryParameters: params);
    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Request failed: ${response.statusCode}');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  // The API returns null instead of an empty list when nothing is found.
  List<Map<String, dynamic>> _toList(dynamic items) {
    return items is List ? items.cast<Map<String, dynamic>>() : [];
  }

  Recipe _toRecipe(Map<String, dynamic> data) {
    final meals = _toList(data['meals']);
    if (meals.isEmpty) {
      throw Exception('Recipe not found');
    }
    return Recipe.fromJson(meals.first);
  }
}
