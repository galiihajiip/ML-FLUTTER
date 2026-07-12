/// Value equality for [PredictionResult] to support easy comparison in tests.
/// NOTE: Two predictions are considered equal if label + classIndex match.
/// Confidence and timing are intentionally excluded for stable live camera
/// deduplication.
