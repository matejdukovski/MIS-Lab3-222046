import 'package:flutter_test/flutter_test.dart';
import 'package:laboratory_3/models/meal_model.dart';
import 'package:laboratory_3/services/favorites_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final service = FavoritesService.instance;
  final meal = Meal(id: '1', name: 'Pie', thumbnail: 'pie.jpg');

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await service.load();
  });

  test('a favorite is still there after loading again', () async {
    await service.toggle(meal);
    await service.load();

    expect(service.isFavorite('1'), isTrue);
    expect(service.favorites.single.name, 'Pie');
    expect(service.favorites.single.thumbnail, 'pie.jpg');
  });

  test('the second tap removes the favorite', () async {
    await service.toggle(meal);
    await service.toggle(meal);
    await service.load();

    expect(service.favorites, isEmpty);
  });
}
