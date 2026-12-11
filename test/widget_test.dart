import 'package:flutter_test/flutter_test.dart';
import 'package:recipe/models/category.dart';
import 'package:recipe/models/meal.dart';

void main() {
  test('Meal.fromJson keeps only non-empty ingredients', () {
    final meal = Meal.fromJson({
      'idMeal': '52772',
      'strMeal': 'Teriyaki Chicken Casserole',
      'strCategory': 'Chicken',
      'strArea': 'Japanese',
      'strMealThumb': 'https://example.com/a.jpg',
      'strIngredient1': 'soy sauce',
      'strMeasure1': '3/4 cup',
      'strIngredient2': 'water',
      'strMeasure2': '1/2 cup',
      'strIngredient3': '',
      'strMeasure3': '',
      'strIngredient4': null,
      'strMeasure4': null,
    });

    expect(meal.id, '52772');
    expect(meal.area, 'Japanese');
    expect(meal.ingredients, ['3/4 cup soy sauce', '1/2 cup water']);
  });

  test('Meal.fromJson works with the short data from filter.php', () {
    final meal = Meal.fromJson({
      'idMeal': '1',
      'strMeal': 'Fish pie',
      'strMealThumb': 'https://example.com/b.jpg',
    });

    expect(meal.name, 'Fish pie');
    expect(meal.category, isNull);
    expect(meal.ingredients, isEmpty);
  });

  test('Meal toJson and fromJson give the same meal back', () {
    final meal = Meal(id: '7', name: 'Soup', thumbnail: 'x.jpg');
    final copy = Meal.fromJson(meal.toJson());
    expect(copy.id, '7');
    expect(copy.name, 'Soup');
  });

  test('Category.fromJson', () {
    final category = Category.fromJson({
      'idCategory': '1',
      'strCategory': 'Beef',
      'strCategoryThumb': 'https://example.com/beef.png',
      'strCategoryDescription': 'Beef dishes',
    });
    expect(category.name, 'Beef');
  });
}
