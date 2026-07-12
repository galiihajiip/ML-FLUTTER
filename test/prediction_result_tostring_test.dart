import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/data/models/prediction_result.dart';

void main() {
  group('PredictionResult.toString', () {
    test('includes label and percentage', () {
      const r = PredictionResult(
        label: 'pizza',
        confidence: 0.95,
        classIndex: 10,
        inferenceTime: Duration(milliseconds: 100),
      );
      expect(r.toString(), contains('pizza'));
      expect(r.toString(), contains('95.0%'));
    });
  });
}
