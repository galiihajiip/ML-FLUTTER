/// Normalizes model class labels into query strings suitable for TheMealDB
/// search API, without altering the semantic meaning of the label.
class LabelNormalizer {
  LabelNormalizer._();

  static String basic(String label) {
    return label.trim().replaceAll(RegExp(r'\s+'), ' ').replaceAll('_', ' ');
  }

  /// Returns an ordered list of fallback query candidates to try against
  /// TheMealDB, from most specific to least specific. Bounded in length so
  /// we never spam the API.
  static List<String> candidates(String label) {
    final normalized = basic(label);
    final result = <String>[normalized];

    final withoutParens = normalized
        .replaceAll(RegExp(r'\s*\([^)]*\)'), '')
        .trim();
    if (withoutParens.isNotEmpty && withoutParens != normalized) {
      result.add(withoutParens);
    }

    final firstWord = normalized.split(' ').first;
    if (firstWord.isNotEmpty &&
        firstWord != normalized &&
        firstWord.length > 2) {
      result.add(firstWord);
    }

    return result.take(3).toList();
  }
}
