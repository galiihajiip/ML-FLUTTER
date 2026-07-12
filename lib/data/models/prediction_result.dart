import '../../core/config/app_config.dart';

/// Immutable result of running the food classifier on one image/frame.
class PredictionResult {
  const PredictionResult({
    required this.label,
    required this.confidence,
    required this.classIndex,
    required this.inferenceTime,
  });

  final String label;

  /// Value in [0, 1].
  final double confidence;
  final int classIndex;
  final Duration inferenceTime;

  String get confidencePercentText =>
      '${(confidence * 100).toStringAsFixed(1)}%';

  bool get isLowConfidence => confidence < AppConfig.lowConfidenceThreshold;

  @override
  String toString() => 'PredictionResult($label, $confidencePercentText)';
}
