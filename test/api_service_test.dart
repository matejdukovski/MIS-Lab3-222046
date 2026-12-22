import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:laboratory_3/services/api_service.dart';

ApiService serviceReturning(Object body, {int status = 200, List<Uri>? log}) {
  return ApiService(
    client: MockClient((request) async {
      log?.add(request.url);
      return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
    }),
  );
}

void main() {
  test('reads categories', () async {
    final categories = await serviceReturning({
      'categories': [
        {
          'idCategory': '1',
          'strCategory': 'Beef',
          'strCategoryThumb': 'beef.png',
          'strCategoryDescription': 'About beef',
        },
      ],
    }).getCategories();

    expect(categories.single.name, 'Beef');
    expect(categories.single.description, 'About beef');
  });

  test('search keeps only meals from the selected category', () async {
    final log = <Uri>[];
    final meals = await serviceReturning({
      'meals': [
        {'idMeal': '1', 'strMeal': 'Chicken pie', 'strCategory': 'Chicken'},
        {'idMeal': '2', 'strMeal': 'Beef pie', 'strCategory': 'Beef'},
      ],
    }, log: log).searchMeals('pie & mash', 'Beef');

    expect(meals.map((m) => m.id), ['2']);
    expect(log.single.queryParameters['s'], 'pie & mash');
  });

  test('null meals become an empty list', () async {
    final service = serviceReturning({'meals': null});
    expect(await service.searchMeals('zzz', 'Beef'), isEmpty);
    expect(await service.getMealsByCategory('Nope'), isEmpty);
    expect(service.getRecipe('0'), throwsException);
  });

  test('recipe skips empty ingredients and handles a missing video', () async {
    final recipe = await serviceReturning({
      'meals': [
        {
          'idMeal': '1',
          'strMeal': 'Crème brûlée',
          'strIngredient1': 'Cream',
          'strMeasure1': '1 cup ',
          'strIngredient2': '',
          'strMeasure2': ' ',
          'strIngredient3': null,
          'strYoutube': null,
        },
      ],
    }).getRecipe('1');

    expect(recipe.name, 'Crème brûlée');
    expect(recipe.ingredients.single.measure, '1 cup');
    expect(recipe.youtubeUrl, isEmpty);
  });

  test('throws when the server returns an error', () {
    expect(serviceReturning({}, status: 500).getCategories(), throwsException);
  });
}
