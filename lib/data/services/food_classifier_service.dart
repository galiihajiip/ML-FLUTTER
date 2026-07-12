import 'package:flutter/services.dart' show rootBundle;

import '../../core/config/app_config.dart';
import '../../core/error/app_exception.dart';

/// Loads and reconciles the model's associated label file against the
/// model's actual output tensor length. The label file always contains a
/// leading `__background__` entry; depending on the exported model, the
/// output tensor may or may not include a slot for it.
class FoodClassifierService {
  List<String>? _labels;

  Future<List<String>> loadLabels() async {
    if (_labels != null) return _labels!;
    final raw = await rootBundle.loadString(AppConfig.labelAssetPath);
    _labels = raw
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    return _labels!;
  }

  /// Reconciles [outputLength] (size of the model's output tensor) against
  /// the loaded label list and returns the label list to index directly
  /// into the output tensor.
  List<String> reconcileLabels(List<String> labels, int outputLength) {
    if (outputLength == labels.length) {
      return labels;
    }
    if (outputLength == labels.length - 1 && labels.first == '__background__') {
      return labels.sublist(1);
    }
    throw ModelCompatibilityException(
      'Model output length ($outputLength) does not match label count '
      '(${labels.length}) with or without the background class.',
    );
  }
}
