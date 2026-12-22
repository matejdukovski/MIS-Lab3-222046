import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/home.dart';
import 'screens/recipe_details.dart';
import 'services/favorites_service.dart';
import 'services/notification_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
  } catch (e) {
    // The recipes and the local reminder work without Firebase too.
    debugPrint('Firebase is not available: $e');
  }
  await FavoritesService.instance.load();

  runApp(const RecipesApp());

  await WidgetsBinding.instance.waitUntilFirstFrameRasterized;
  await NotificationService.instance.init(onOpened: _openRandomRecipe);
}

void _openRandomRecipe() {
  navigatorKey.currentState?.push(
    MaterialPageRoute(builder: (_) => const RecipeDetailsPage.random()),
  );
}

class RecipesApp extends StatelessWidget {
  const RecipesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Recipes App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const HomePage(),
    );
  }
}
