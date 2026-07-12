import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/data/models/nutrition_info.dart';

void main() {
  group('NutritionInfo.tryParse edge cases', () {
    test('returns null if calories missing', () {
      final result = NutritionInfo.tryParse({
        'carbohydratesGrams': 30.0,
        'fatGrams': 5.0,
        'fiberGrams': 2.0,
        'proteinGrams': 10.0,
      });
      expect(result, isNull);
    });

    test('returns null if negative value supplied', () {
      final result = NutritionInfo.tryParse({
        'calories': -100.0,
        'carbohydratesGrams': 30.0,
        'fatGrams': 5.0,
        'fiberGrams': 2.0,
        'proteinGrams': 10.0,
      });
      expect(result, isNull);
    });

    test('returns null if value is not a number', () {
      final result = NutritionInfo.tryParse({
        'calories': 'not a number',
        'carbohydratesGrams': 30.0,
        'fatGrams': 5.0,
        'fiberGrams': 2.0,
        'proteinGrams': 10.0,
      });
      expect(result, isNull);
    });
  });
}
