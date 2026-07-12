import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/error/app_exception.dart';

void main() {
  group('ImageSourceException', () {
    test('is an AppException', () {
      expect(const ImageSourceException('no image'), isA<AppException>());
    });

    test('toString returns the message', () {
      const e = ImageSourceException('camera unavailable');
      expect(e.toString(), 'camera unavailable');
    });
  });
}
