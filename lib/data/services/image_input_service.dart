import 'dart:io';

import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

/// Wraps [ImagePicker] and [ImageCropper] behind a single, testable
/// service so UI code never talks to the plugins directly.
class ImageInputService {
  final ImagePicker _picker = ImagePicker();

  /// Returns null if the user cancelled the picker (not treated as error).
  Future<File?> pickFromCamera() => _pick(ImageSource.camera);

  Future<File?> pickFromGallery() => _pick(ImageSource.gallery);

  Future<File?> _pick(ImageSource source) async {
    final xfile = await _picker.pickImage(source: source, imageQuality: 90);
    if (xfile == null) return null;
    return File(xfile.path);
  }

  /// Returns null if the user cancelled cropping.
  Future<File?> crop(File source) async {
    final cropped = await ImageCropper().cropImage(
      sourcePath: source.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      compressQuality: 90,
      maxWidth: 1024,
      maxHeight: 1024,
      uiSettings: [
        AndroidUiSettings(toolbarTitle: 'Crop Image', lockAspectRatio: true),
        IOSUiSettings(title: 'Crop Image', aspectRatioLockEnabled: true),
      ],
    );
    if (cropped == null) return null;
    return File(cropped.path);
  }
}
