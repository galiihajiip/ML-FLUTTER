import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/config/inference_constants.dart';

void main() {
  group('InferenceConstants', () {
    test('topK is positive', () {
      expect(InferenceConstants.topK, greaterThan(0));
    });

    test('inferenceTimeout is positive', () {
      expect(InferenceConstants.inferenceTimeout.inSeconds, greaterThan(0));
    });

    test('resultCacheSize is positive', () {
      expect(InferenceConstants.resultCacheSize, greaterThan(0));
    });
  });
}
