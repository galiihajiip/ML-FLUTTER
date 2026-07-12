import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/data/models/meal.dart';

void main() {
  group('Meal.fromJson ingredient parsing', () {
    test('skips empty ingredient entries', () {
      final json = <String, dynamic>{
        'idMeal': '1',
        'strMeal': 'Test Meal',
        'strMealThumb': '',
        'strInstructions': 'Cook it.',
        'strIngredient1': 'Rice',
        'strMeasure1': '200g',
        'strIngredient2': '',
        'strMeasure2': '',
      };
      final meal = Meal.fromJson(json);
      expect(meal.ingredients.length, 1);
      expect(meal.ingredients.first.name, 'Rice');
    });

    test('handles null ingredient fields gracefully', () {
      final json = <String, dynamic>{
        'idMeal': '2',
        'strMeal': 'Empty Meal',
        'strMealThumb': null,
        'strInstructions': null,
      };
      final meal = Meal.fromJson(json);
      expect(meal.ingredients, isEmpty);
      expect(meal.instructions, '');
    });
  });
}
