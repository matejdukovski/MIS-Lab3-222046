import 'package:material_ui/material_ui.dart';

import '../models/category_model.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';
import '../widgets/error_message.dart';
import '../widgets/favorites_page_button.dart';
import '../widgets/random_recipe_button.dart';
import '../widgets/search_field.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService _api = ApiService();
  late Future<List<Category>> _categories;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _categories = _api.getCategories();
  }

  void _reload() {
    setState(() {
      _categories = _api.getCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Рецепти - 222046'),
        centerTitle: true,
        actions: const [FavoritesPageButton(), RandomRecipeButton()],
      ),
      body: FutureBuilder<List<Category>>(
        future: _categories,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorMessage(onRetry: _reload);
          }

          final categories = snapshot.data!
              .where((c) => c.name.toLowerCase().contains(_query))
              .toList();

          return Column(
            children: [
              SearchField(
                hint: 'Пребарај категории',
                onChanged: (value) {
                  setState(() => _query = value.trim().toLowerCase());
                },
              ),
              Expanded(
                child: categories.isEmpty
                    ? const Center(child: Text('Нема пронајдени категории'))
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: categories.length,
                        itemBuilder: (context, index) =>
                            CategoryCard(category: categories[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
