/// Extension methods on [String] used throughout the app.
extension StringX on String {
  /// Capitalizes the first letter of every word.
  String toTitleCase() {
    if (isEmpty) return this;
    return split(' ')
        .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  /// Returns null if the string is empty, otherwise returns this.
  String? get nullIfEmpty => isEmpty ? null : this;
}
