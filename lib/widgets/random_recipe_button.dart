import 'package:material_ui/material_ui.dart';

import '../screens/recipe_details.dart';

class RandomRecipeButton extends StatelessWidget {
  const RandomRecipeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.shuffle),
      tooltip: 'Рандом рецепт на денот',
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RecipeDetailsPage.random()),
        );
      },
    );
  }
}
