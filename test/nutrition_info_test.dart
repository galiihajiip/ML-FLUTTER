import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/data/models/nutrition_info.dart';

void main() {
  test('parses valid nutrition JSON', () {
    final info = NutritionInfo.tryParse(const {
      'calories': 450,
      'carbohydratesGrams': 40,
      'fatGrams': 15.5,
      'fiberGrams': 3,
      'proteinGrams': 25,
    });

    expect(info, isNotNull);
    expect(info!.calories, 450);
    expect(info.fatGrams, 15.5);
  });

  test('rejects negative values instead of silently zeroing', () {
    final info = NutritionInfo.tryParse(const {
      'calories': -5,
      'carbohydratesGrams': 40,
      'fatGrams': 15.5,
      'fiberGrams': 3,
      'proteinGrams': 25,
    });
    expect(info, isNull);
  });

  test('rejects missing fields', () {
    final info = NutritionInfo.tryParse(const {'calories': 450});
    expect(info, isNull);
  });
}
