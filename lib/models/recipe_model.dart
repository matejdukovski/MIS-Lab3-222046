class Ingredient {
  final String name;
  final String measure;

  Ingredient({required this.name, required this.measure});
}

class Recipe {
  final String id;
  final String name;
  final String thumbnail;
  final String category;
  final String area;
  final String instructions;
  final String youtubeUrl;
  final List<Ingredient> ingredients;

  Recipe({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.category,
    required this.area,
    required this.instructions,
    required this.youtubeUrl,
    required this.ingredients,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    // The API returns the ingredients as strIngredient1..strIngredient20,
    // and the unused ones are empty or null.
    final List<Ingredient> ingredients = [];
    for (int i = 1; i <= 20; i++) {
      final String name = (json['strIngredient$i'] ?? '').trim();
      final String measure = (json['strMeasure$i'] ?? '').trim();
      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, measure: measure));
      }
    }

    return Recipe(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      thumbnail: json['strMealThumb'] ?? '',
      category: json['strCategory'] ?? '',
      area: json['strArea'] ?? json['strCountry'] ?? '',
      instructions: (json['strInstructions'] ?? '').trim(),
      youtubeUrl: (json['strYoutube'] ?? '').trim(),
      ingredients: ingredients,
    );
  }
}
