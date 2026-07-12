import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/config/app_dimensions.dart';

void main() {
  group('AppDimensions', () {
    test('paddingSmall is less than paddingMedium', () {
      expect(AppDimensions.paddingSmall, lessThan(AppDimensions.paddingMedium));
    });

    test('paddingMedium is less than paddingLarge', () {
      expect(AppDimensions.paddingMedium, lessThan(AppDimensions.paddingLarge));
    });

    test('borderRadius is positive', () {
      expect(AppDimensions.borderRadius, greaterThan(0));
    });
  });
}
