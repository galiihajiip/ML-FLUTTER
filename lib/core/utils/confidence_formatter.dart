import '../data/models/prediction_result.dart';

/// Formats [PredictionResult] confidence into UI-ready labels.
extension ConfidenceFormatter on PredictionResult {
  /// Returns a descriptive confidence level label.
  String get confidenceLevel {
    if (confidence >= 0.8) return 'High';
    if (confidence >= 0.5) return 'Medium';
    if (confidence >= 0.3) return 'Low';
    return 'Very Low';
  }
}
