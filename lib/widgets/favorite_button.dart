import 'package:material_ui/material_ui.dart';

import '../models/meal_model.dart';
import '../services/favorites_service.dart';

class FavoriteButton extends StatelessWidget {
  final Meal meal;

  const FavoriteButton({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    final favorites = FavoritesService.instance;

    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        final bool isFavorite = favorites.isFavorite(meal.id);
        return IconButton(
          icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
          color: Colors.red,
          tooltip: isFavorite ? 'Отстрани од омилени' : 'Додади во омилени',
          onPressed: () => favorites.toggle(meal),
        );
      },
    );
  }
}
