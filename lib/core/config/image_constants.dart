/// Constants related to image processing dimensions.
class ImageConstants {
  ImageConstants._();

  /// Input size expected by the TFLite model (square).
  static const int modelInputSize = 224;

  /// Maximum dimension for cropped user photos before inference.
  static const int maxPickerDimension = 1024;

  /// JPEG quality for picked/cropped images.
  static const int pickerQuality = 90;
}
