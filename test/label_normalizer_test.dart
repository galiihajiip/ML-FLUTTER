import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/utils/label_normalizer.dart';

void main() {
  test('basic trims and collapses whitespace and underscores', () {
    expect(
      LabelNormalizer.basic('  Nasi_lemak   spesial  '),
      'Nasi lemak spesial',
    );
  });

  test('candidates includes normalized form and bounded fallbacks', () {
    final result = LabelNormalizer.candidates('Beef bourguignon (classic)');
    expect(result.first, 'Beef bourguignon (classic)');
    expect(result.length, lessThanOrEqualTo(3));
    expect(result.any((c) => c == 'Beef bourguignon'), isTrue);
  });
}
