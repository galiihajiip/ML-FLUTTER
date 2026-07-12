import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/utils/duration_formatter.dart';

void main() {
  group('DurationFormatter', () {
    test('shows ms for durations under 1 second', () {
      expect(const Duration(milliseconds: 234).toInferenceLabel(), '234 ms');
    });

    test('shows seconds for durations over 1 second', () {
      expect(const Duration(milliseconds: 1200).toInferenceLabel(), '1.2 s');
    });
  });
}
