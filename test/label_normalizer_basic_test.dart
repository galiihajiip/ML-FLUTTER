import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/utils/label_normalizer.dart';

void main() {
  group('LabelNormalizer.basic', () {
    test('trims leading whitespace', () {
      expect(LabelNormalizer.basic('  rice'), 'rice');
    });
    test('collapses multiple spaces', () {
      expect(LabelNormalizer.basic('nasi  goreng'), 'nasi goreng');
    });
    test('replaces underscores', () {
      expect(LabelNormalizer.basic('french_fries'), 'french fries');
    });
  });
}
