import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/data/services/food_classifier_service.dart';
import 'package:food_recognizer_app/core/error/app_exception.dart';

void main() {
  final service = FoodClassifierService();

  group('reconcileLabels', () {
    test('direct mapping when output length matches label count', () {
      final labels = ['__background__', 'Sushi', 'Satay'];
      final result = service.reconcileLabels(labels, 3);
      expect(result, labels);
    });

    test('drops background when output is one shorter', () {
      final labels = ['__background__', 'Sushi', 'Satay'];
      final result = service.reconcileLabels(labels, 2);
      expect(result, ['Sushi', 'Satay']);
    });

    test('throws ModelCompatibilityException on mismatch', () {
      final labels = ['__background__', 'Sushi', 'Satay'];
      expect(
        () => service.reconcileLabels(labels, 10),
        throwsA(isA<ModelCompatibilityException>()),
      );
    });
  });
}
