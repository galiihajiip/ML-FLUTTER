import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:food_recognizer_app/presentation/pages/home_page.dart';
import 'package:food_recognizer_app/presentation/controllers/food_recognizer_controller.dart';

void main() {
  testWidgets('HomePage shows title and analyze button', (tester) async {
    final controller = FoodRecognizerController();
    await tester.pumpWidget(
      MaterialApp(home: HomePage(controller: controller)),
    );

    expect(find.text('Food Recognizer'), findsOneWidget);
    expect(find.text('Analyze Food'), findsOneWidget);
  });
}
