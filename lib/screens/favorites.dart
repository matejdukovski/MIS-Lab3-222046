import 'package:material_ui/material_ui.dart';

import '../services/favorites_service.dart';
import '../widgets/meal_grid.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesService.instance;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Омилени рецепти'),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: favorites,
        builder: (context, _) {
          if (favorites.favorites.isEmpty) {
            return const Center(child: Text('Немате омилени рецепти'));
          }
          return MealGrid(meals: favorites.favorites);
        },
      ),
    );
  }
}
