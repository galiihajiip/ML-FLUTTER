import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/config/api_endpoints.dart';

void main() {
  group('ApiEndpoints base URL', () {
    test('mealDbBase contains themealdb.com', () {
      expect(ApiEndpoints.mealDbBase, contains('themealdb.com'));
    });
    test('mealDbSearch uses https', () {
      final uri = ApiEndpoints.mealDbSearch('pizza');
      expect(uri.scheme, 'https');
    });
    test('mealDbLookup uses https', () {
      final uri = ApiEndpoints.mealDbLookup('999');
      expect(uri.scheme, 'https');
    });
  });
}
