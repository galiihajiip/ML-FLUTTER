import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/config/image_constants.dart';

void main() {
  group('ImageConstants', () {
    test('modelInputSize equals 224', () {
      expect(ImageConstants.modelInputSize, 224);
    });

    test('maxPickerDimension is reasonable', () {
      expect(ImageConstants.maxPickerDimension, greaterThanOrEqualTo(224));
    });

    test('pickerQuality is between 1 and 100', () {
      expect(ImageConstants.pickerQuality, inInclusiveRange(1, 100));
    });
  });
}
