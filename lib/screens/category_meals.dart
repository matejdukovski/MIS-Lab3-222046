import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/meal_model.dart';
import '../services/api_service.dart';
import '../widgets/error_message.dart';
import '../widgets/favorites_page_button.dart';
import '../widgets/meal_grid.dart';
import '../widgets/random_recipe_button.dart';
import '../widgets/search_field.dart';

class CategoryMealsPage extends StatefulWidget {
  final String category;

  const CategoryMealsPage({super.key, required this.category});

  @override
  State<CategoryMealsPage> createState() => _CategoryMealsPageState();
}

class _CategoryMealsPageState extends State<CategoryMealsPage> {
  final ApiService _api = ApiService();
  late Future<List<Meal>> _meals;
  Timer? _debounce;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _meals = _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<List<Meal>> _load() {
    return _query.isEmpty
        ? _api.getMealsByCategory(widget.category)
        : _api.searchMeals(_query, widget.category);
  }

  void _reload() {
    setState(() {
      _meals = _load();
    });
  }

  // Wait until the user stops typing, so that a request
  // is not sent for every letter.
  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _query = value.trim();
      _reload();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.category),
        centerTitle: true,
        actions: const [FavoritesPageButton(), RandomRecipeButton()],
      ),
      body: Column(
        children: [
          SearchField(hint: 'Пребарај јадења', onChanged: _onSearchChanged),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _meals,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorMessage(onRetry: _reload);
                }

                final meals = snapshot.data!;
                if (meals.isEmpty) {
                  return const Center(child: Text('Нема пронајдени јадења'));
                }
                return MealGrid(meals: meals);
              },
            ),
          ),
        ],
      ),
    );
  }
}
