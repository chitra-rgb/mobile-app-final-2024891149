import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_explorer/models/category.dart';
import 'package:recipe_explorer/models/meal.dart';

void main() {
  test('Category.fromJson parses category fields', () {
    final category = Category.fromJson({
      'strCategory': 'Chicken',
      'strCategoryThumb': 'https://example.org/chicken.png',
      'strCategoryDescription': 'Chicken dishes',
    });
    expect(category.name, 'Chicken');
    expect(category.imageUrl, contains('chicken.png'));
  });

  test('Meal.fromJson removes blank ingredients and joins measures', () {
    final meal = Meal.fromJson({
      'idMeal': '123',
      'strMeal': 'Test meal',
      'strIngredient1': 'rice',
      'strMeasure1': '1 cup',
      'strIngredient2': '',
      'strMeasure2': '',
      'strIngredient3': 'salt',
      'strMeasure3': null,
    });
    expect(meal.id, '123');
    expect(meal.ingredients, ['1 cup rice', 'salt']);
  });
}
