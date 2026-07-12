import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/data/models/meal.dart';

void main() {
  group('Meal.fromJson default values', () {
    test('uses fallback name when strMeal is null', () {
      final meal = Meal.fromJson({'idMeal': '1'});
      expect(meal.name, 'Unknown meal');
    });
    test('uses empty string for missing id', () {
      final meal = Meal.fromJson({});
      expect(meal.id, '');
    });
  });
}
