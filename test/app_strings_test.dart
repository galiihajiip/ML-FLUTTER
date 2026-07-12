import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/config/app_strings.dart';

void main() {
  group('AppStrings', () {
    test('appTitle is not empty', () {
      expect(AppStrings.appTitle, isNotEmpty);
    });

    test('retryLabel is not empty', () {
      expect(AppStrings.retryLabel, isNotEmpty);
    });
  });
}
