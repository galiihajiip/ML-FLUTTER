import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Decodes raw image bytes and returns a pixel buffer with EXIF orientation
/// already applied, so downstream consumers never have to reason about
/// rotation metadata.
img.Image? decodeAndOrient(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  return img.bakeOrientation(decoded);
}

/// Center-crops [image] to a square and resizes it to [size]x[size].
/// This avoids stretching distortion compared to a naive resize.
img.Image centerCropSquareResize(img.Image image, int size) {
  final shortest = image.width < image.height ? image.width : image.height;
  final offsetX = (image.width - shortest) ~/ 2;
  final offsetY = (image.height - shortest) ~/ 2;
  final cropped = img.copyCrop(
    image,
    x: offsetX,
    y: offsetY,
    width: shortest,
    height: shortest,
  );
  return img.copyResize(
    cropped,
    width: size,
    height: size,
    interpolation: img.Interpolation.linear,
  );
}
