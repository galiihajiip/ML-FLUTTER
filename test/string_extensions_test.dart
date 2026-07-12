import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/utils/string_extensions.dart';

void main() {
  group('StringX', () {
    test('toTitleCase converts all words', () {
      expect('nasi goreng'.toTitleCase(), 'Nasi Goreng');
    });

    test('toTitleCase handles single word', () {
      expect('sushi'.toTitleCase(), 'Sushi');
    });

    test('nullIfEmpty returns null for empty string', () {
      expect(''.nullIfEmpty, isNull);
    });

    test('nullIfEmpty returns self for non-empty string', () {
      expect('hello'.nullIfEmpty, 'hello');
    });
  });
}
