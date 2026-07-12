import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/utils/load_state.dart';

void main() {
  group('LoadState', () {
    test('Idle is a LoadState', () {
      expect(const Idle<String>(), isA<LoadState<String>>());
    });

    test('Loading is a LoadState', () {
      expect(const Loading<int>(), isA<LoadState<int>>());
    });

    test('Success holds data', () {
      const s = Success<String>('hello');
      expect(s.data, 'hello');
    });

    test('Failure holds message', () {
      const f = Failure<void>('something went wrong');
      expect(f.message, 'something went wrong');
    });

    test('Empty is a LoadState', () {
      expect(const Empty<List<String>>(), isA<LoadState<List<String>>>());
    });
  });
}
