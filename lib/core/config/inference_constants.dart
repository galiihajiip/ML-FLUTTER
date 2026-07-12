/// Thresholds and limits for the ML inference pipeline.
class InferenceConstants {
  InferenceConstants._();

  /// Number of top predictions to consider.
  static const int topK = 5;

  /// Maximum number of inference results to cache in memory.
  static const int resultCacheSize = 10;

  /// Timeout for a single inference call in the background isolate.
  static const Duration inferenceTimeout = Duration(seconds: 30);
}
