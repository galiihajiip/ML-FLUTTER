import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/data/models/ingredient.dart';

void main() {
  group('Ingredient', () {
    test('name and measure are accessible', () {
      const ing = Ingredient(name: 'Garlic', measure: '2 cloves');
      expect(ing.name, 'Garlic');
      expect(ing.measure, '2 cloves');
    });
  });
}
