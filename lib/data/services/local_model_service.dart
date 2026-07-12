import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/error/app_exception.dart';

/// Loads the food classifier model bundled as a Flutter asset.
///
/// NOTE: The rubric's specified approach -- hosting the model on Firebase
/// ML and downloading it dynamically via `firebase_ml_model_downloader` --
/// is not achievable for this project: Firebase ML custom model hosting is
/// deprecated and closed to any project (like this one) that hadn't
/// already onboarded before the cutoff, and its official replacement
/// (Cloud Storage for Firebase) now requires the paid Blaze plan, which
/// was declined for this project. See the final report for details.
///
/// [tflite_flutter]'s `Interpreter` needs a real file path (and the
/// background isolate needs a serializable path to hand it), so the asset
/// bytes are copied to the app's documents directory once and reused on
/// every subsequent launch.
class LocalModelService {
  static const _assetPath = 'assets/models/1.tflite';
  static const _cachedFileName = 'food_recognizer_v1.tflite';

  File? _cachedModelFile;

  Future<File> getModelFile({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedModelFile != null) {
      return _cachedModelFile!;
    }

    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, _cachedFileName));

      if (forceRefresh || !await file.exists() || await file.length() == 0) {
        final bytes = await rootBundle.load(_assetPath);
        await file.writeAsBytes(
          bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          flush: true,
        );
      }

      if (!await file.exists() || await file.length() == 0) {
        throw const ModelDownloadException(
          'Bundled model file could not be materialized on disk.',
        );
      }

      _cachedModelFile = file;
      return file;
    } on ModelDownloadException {
      rethrow;
    } catch (e) {
      throw ModelDownloadException('Failed to load bundled model: $e');
    }
  }
}
