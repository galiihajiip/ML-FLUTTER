import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/error/app_exception.dart';

void main() {
  group('AppException subclasses', () {
    test('ModelDownloadException implements Exception', () {
      expect(
        const ModelDownloadException('failed'),
        isA<Exception>(),
      );
    });

    test('InferenceException toString returns message', () {
      const e = InferenceException('inference failed');
      expect(e.toString(), 'inference failed');
    });

    test('GeminiException is AppException', () {
      const e = GeminiException('api error');
      expect(e, isA<AppException>());
    });

    test('MealDbException carries correct message', () {
      const e = MealDbException('404 not found');
      expect(e.message, '404 not found');
    });
  });
}
