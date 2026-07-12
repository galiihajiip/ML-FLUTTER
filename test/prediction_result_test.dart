import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/data/models/prediction_result.dart';

void main() {
  test('formats confidence as percent text', () {
    const result = PredictionResult(
      label: 'Sushi',
      confidence: 0.876,
      classIndex: 5,
      inferenceTime: Duration(milliseconds: 120),
    );
    expect(result.confidencePercentText, '87.6%');
  });

  test('flags low confidence below threshold', () {
    const low = PredictionResult(
      label: 'Vase',
      confidence: 0.12,
      classIndex: 0,
      inferenceTime: Duration(milliseconds: 90),
    );
    const high = PredictionResult(
      label: 'Satay',
      confidence: 0.91,
      classIndex: 3,
      inferenceTime: Duration(milliseconds: 90),
    );
    expect(low.isLowConfidence, isTrue);
    expect(high.isLowConfidence, isFalse);
  });
}
