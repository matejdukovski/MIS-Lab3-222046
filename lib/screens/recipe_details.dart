import 'package:material_ui/material_ui.dart';

import '../models/recipe_model.dart';
import '../services/api_service.dart';
import '../widgets/error_message.dart';
import '../widgets/recipe_view.dart';

/// Shows the recipe with the given id, or a random recipe
/// when it is opened with [RecipeDetailsPage.random].
class RecipeDetailsPage extends StatefulWidget {
  final String? mealId;

  const RecipeDetailsPage({super.key, required String this.mealId});

  const RecipeDetailsPage.random({super.key}) : mealId = null;

  @override
  State<RecipeDetailsPage> createState() => _RecipeDetailsPageState();
}

class _RecipeDetailsPageState extends State<RecipeDetailsPage> {
  final ApiService _api = ApiService();
  late Future<Recipe> _recipe;

  @override
  void initState() {
    super.initState();
    _recipe = _load();
  }

  Future<Recipe> _load() {
    final String? id = widget.mealId;
    return id == null ? _api.getRandomRecipe() : _api.getRecipe(id);
  }

  void _reload() {
    setState(() {
      _recipe = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isRandom = widget.mealId == null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(isRandom ? 'Рандом рецепт на денот' : 'Рецепт'),
        centerTitle: true,
      ),
      body: FutureBuilder<Recipe>(
        future: _recipe,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorMessage(onRetry: _reload);
          }
          return RecipeView(recipe: snapshot.data!);
        },
      ),
    );
  }
}
