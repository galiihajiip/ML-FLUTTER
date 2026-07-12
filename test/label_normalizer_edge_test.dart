import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/utils/label_normalizer.dart';

void main() {
  group('LabelNormalizer edge cases', () {
    test('basic trims and normalizes spaces', () {
      expect(LabelNormalizer.basic('  nasi  goreng  '), 'nasi goreng');
    });

    test('basic replaces underscores with spaces', () {
      expect(LabelNormalizer.basic('beef_steak'), 'beef steak');
    });

    test('candidates returns max 3 entries', () {
      final c = LabelNormalizer.candidates('chicken tikka masala (spicy)');
      expect(c.length, lessThanOrEqualTo(3));
    });

    test('candidates for simple label returns only one entry', () {
      final c = LabelNormalizer.candidates('sushi');
      expect(c, ['sushi']);
    });
  });
}
