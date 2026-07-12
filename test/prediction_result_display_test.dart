import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/data/models/prediction_result.dart';

void main() {
  group('PredictionResult confidencePercentText', () {
    test('shows correct percentage string', () {
      const r = PredictionResult(
        label: 'sushi',
        confidence: 0.875,
        classIndex: 0,
        inferenceTime: Duration(milliseconds: 50),
      );
      expect(r.confidencePercentText, '87.5%');
    });

    test('isLowConfidence is true below threshold', () {
      const r = PredictionResult(
        label: 'unknown',
        confidence: 0.1,
        classIndex: 0,
        inferenceTime: Duration(milliseconds: 50),
      );
      expect(r.isLowConfidence, isTrue);
    });
  });
}
