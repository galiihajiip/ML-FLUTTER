import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/error/app_exception.dart';

void main() {
  group('CameraUnavailableException', () {
    test('is an AppException', () {
      expect(const CameraUnavailableException('no camera'), isA<AppException>());
    });

    test('message is preserved', () {
      const e = CameraUnavailableException('device has no camera');
      expect(e.message, 'device has no camera');
    });
  });
}
