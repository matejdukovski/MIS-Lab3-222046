import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal_model.dart';
import '../models/recipe_model.dart';
import 'favorite_button.dart';
import 'network_photo.dart';

class RecipeView extends StatelessWidget {
  final Recipe recipe;

  const RecipeView({super.key, required this.recipe});

  Future<void> _openYoutube(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    bool opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(recipe.youtubeUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Видеото не може да се отвори')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).colorScheme.primary;
    final TextStyle sectionTitle = TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      color: primary,
    );

    return SingleChildScrollView(
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NetworkPhoto(
              url: recipe.thumbnail,
              width: double.infinity,
              height: 280,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          recipe.name,
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      FavoriteButton(
                        meal: Meal(
                          id: recipe.id,
                          name: recipe.name,
                          thumbnail: recipe.thumbnail,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (recipe.category.isNotEmpty)
                        Chip(
                          avatar: const Icon(Icons.restaurant),
                          label: Text(recipe.category),
                        ),
                      if (recipe.area.isNotEmpty)
                        Chip(
                          avatar: const Icon(Icons.place),
                          label: Text(recipe.area),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Состојки', style: sectionTitle),
                  const SizedBox(height: 8),
                  for (final ingredient in recipe.ingredients)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check, size: 18, color: primary),
                          const SizedBox(width: 8),
                          Expanded(child: Text(ingredient.name)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ingredient.measure,
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text('Инструкции', style: sectionTitle),
                  const SizedBox(height: 8),
                  Text(
                    recipe.instructions,
                    style: const TextStyle(fontSize: 15, height: 1.4),
                  ),
                  if (recipe.youtubeUrl.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Center(
                      child: FilledButton.icon(
                        onPressed: () => _openYoutube(context),
                        icon: const Icon(Icons.play_circle),
                        label: const Text('Погледни на YouTube'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
