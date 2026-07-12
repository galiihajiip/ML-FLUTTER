import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/config/gemini_constants.dart';

void main() {
  group('GeminiConstants', () {
    test('modelId is not empty', () {
      expect(GeminiConstants.modelId, isNotEmpty);
    });

    test('requestTimeout is positive', () {
      expect(GeminiConstants.requestTimeout.inSeconds, greaterThan(0));
    });

    test('maxRetries is non-negative', () {
      expect(GeminiConstants.maxRetries, greaterThanOrEqualTo(0));
    });
  });
}
