import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/utils/load_state.dart';

void main() {
  group('LoadState pattern matching', () {
    test('Idle matches idle', () {
      const s = Idle<int>();
      expect(s, isA<Idle<int>>());
    });
    test('Loading matches loading', () {
      const s = Loading<int>();
      expect(s, isA<Loading<int>>());
    });
    test('Success matches success', () {
      const s = Success<int>(42);
      expect(s, isA<Success<int>>());
    });
    test('Empty matches empty', () {
      const s = Empty<int>();
      expect(s, isA<Empty<int>>());
    });
    test('Failure matches failure', () {
      const s = Failure<int>('err');
      expect(s, isA<Failure<int>>());
    });
  });
}
