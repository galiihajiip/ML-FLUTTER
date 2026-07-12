import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/error/app_exception.dart';

void main() {
  group('ModelCompatibilityException', () {
    test('is an AppException', () {
      expect(
        const ModelCompatibilityException('output mismatch'),
        isA<AppException>(),
      );
    });

    test('preserves message', () {
      const e = ModelCompatibilityException('label count mismatch');
      expect(e.message, 'label count mismatch');
    });
  });
}
