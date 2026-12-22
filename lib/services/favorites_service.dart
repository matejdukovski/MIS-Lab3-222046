import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal_model.dart';

/// Keeps the favorite recipes and saves them on the device, so that
/// they are still there after the application is closed.
class FavoritesService extends ChangeNotifier {
  FavoritesService._();

  static final FavoritesService instance = FavoritesService._();

  static const String _key = 'favorite_meals';

  final List<Meal> _favorites = [];

  List<Meal> get favorites => List.unmodifiable(_favorites);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key) ?? [];
    _favorites
      ..clear()
      ..addAll(saved.map((item) => Meal.fromJson(jsonDecode(item))));
    notifyListeners();
  }

  bool isFavorite(String mealId) => _favorites.any((m) => m.id == mealId);

  Future<void> toggle(Meal meal) async {
    if (isFavorite(meal.id)) {
      _favorites.removeWhere((m) => m.id == meal.id);
    } else {
      _favorites.add(meal);
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      _favorites.map((m) => jsonEncode(m.toJson())).toList(),
    );
  }
}
