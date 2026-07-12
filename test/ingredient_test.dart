import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/data/models/ingredient.dart';

void main() {
  group('Ingredient toString', () {
    test('shows name and measure when both present', () {
      const ing = Ingredient(name: 'Salt', measure: '1 tsp');
      expect(ing.toString(), 'Salt — 1 tsp');
    });

    test('shows only name when measure is empty', () {
      const ing = Ingredient(name: 'Pepper', measure: '');
      expect(ing.toString(), 'Pepper');
    });
  });
}
