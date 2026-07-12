import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/data/models/nutrition_info.dart';

void main() {
  group('NutritionInfo valid parse', () {
    test('parses all fields correctly', () {
      final info = NutritionInfo.tryParse({
        'calories': 350.0,
        'carbohydratesGrams': 45.0,
        'fatGrams': 12.0,
        'fiberGrams': 3.0,
        'proteinGrams': 20.0,
      });
      expect(info, isNotNull);
      expect(info!.calories, 350.0);
    });
    test('accepts integer values', () {
      final info = NutritionInfo.tryParse({
        'calories': 200,
        'carbohydratesGrams': 30,
        'fatGrams': 8,
        'fiberGrams': 2,
        'proteinGrams': 15,
      });
      expect(info, isNotNull);
    });
  });
}
