import 'package:material_ui/material_ui.dart';

import '../screens/favorites.dart';

class FavoritesPageButton extends StatelessWidget {
  const FavoritesPageButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.favorite),
      tooltip: 'Омилени рецепти',
      onPressed: () {
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const FavoritesPage()));
      },
    );
  }
}
