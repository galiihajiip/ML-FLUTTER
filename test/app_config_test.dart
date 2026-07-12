import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('modelInputSize is 224', () {
      expect(AppConfig.modelInputSize, 224);
    });

    test('lowConfidenceThreshold is less than 1', () {
      expect(AppConfig.lowConfidenceThreshold, lessThan(1.0));
    });

    test('liveInferenceInterval is positive', () {
      expect(AppConfig.liveInferenceInterval.inMilliseconds, greaterThan(0));
    });

    test('stableResultStreak is positive', () {
      expect(AppConfig.stableResultStreak, greaterThan(0));
    });
  });
}
