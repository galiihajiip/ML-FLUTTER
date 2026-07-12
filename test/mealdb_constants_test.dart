import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/config/mealdb_constants.dart';

void main() {
  group('MealDbConstants', () {
    test('maxFallbackQueries is positive', () {
      expect(MealDbConstants.maxFallbackQueries, greaterThan(0));
    });

    test('requestTimeout is positive', () {
      expect(MealDbConstants.requestTimeout.inSeconds, greaterThan(0));
    });
  });
}
