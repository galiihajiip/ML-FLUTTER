import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/data/models/meal.dart';

void main() {
  test('parses ingredients and measures, skipping empty ones', () {
    final json = {
      'idMeal': '52771',
      'strMeal': 'Spicy Arrabiata Penne',
      'strMealThumb': 'https://example.com/thumb.jpg',
      'strInstructions': 'Boil pasta. Make sauce.',
      'strIngredient1': 'Penne',
      'strMeasure1': '1 pound',
      'strIngredient2': '',
      'strMeasure2': '',
      'strIngredient3': 'Olive Oil',
      'strMeasure3': '1/4 cup',
      'strIngredient4': null,
    };

    final meal = Meal.fromJson(json);

    expect(meal.name, 'Spicy Arrabiata Penne');
    expect(meal.ingredients.length, 2);
    expect(meal.ingredients[0].name, 'Penne');
    expect(meal.ingredients[0].measure, '1 pound');
    expect(meal.ingredients[1].name, 'Olive Oil');
  });

  test('defensive defaults on missing fields', () {
    final meal = Meal.fromJson(const {});
    expect(meal.name, 'Unknown meal');
    expect(meal.ingredients, isEmpty);
  });
}
