/// Formats a [Duration] into a human-readable string for inference timing.
extension DurationFormatter on Duration {
  /// Returns '123 ms' for durations under a second, '1.2 s' otherwise.
  String toInferenceLabel() {
    final ms = inMilliseconds;
    if (ms < 1000) return ' ms';
    return ' s';
  }
}
