import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/config/image_constants.dart';

void main() {
  group('ImageConstants sizes', () {
    test('modelInputSize matches expected size', () {
      expect(ImageConstants.modelInputSize, 224);
    });
    test('maxPickerDimension is at least modelInputSize', () {
      expect(
        ImageConstants.maxPickerDimension,
        greaterThanOrEqualTo(ImageConstants.modelInputSize),
      );
    });
  });
}
