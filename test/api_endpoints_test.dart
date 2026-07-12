import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/config/api_endpoints.dart';

void main() {
  group('ApiEndpoints', () {
    test('mealDbSearch builds correct URI', () {
      final uri = ApiEndpoints.mealDbSearch('sushi');
      expect(uri.queryParameters['s'], 'sushi');
      expect(uri.path, contains('search.php'));
    });

    test('mealDbLookup builds correct URI', () {
      final uri = ApiEndpoints.mealDbLookup('12345');
      expect(uri.queryParameters['i'], '12345');
      expect(uri.path, contains('lookup.php'));
    });
  });
}
