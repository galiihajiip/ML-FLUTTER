import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/config/app_colors.dart';

void main() {
  group('AppColors', () {
    test('primarySeed is deepOrange', () {
      expect(AppColors.primarySeed, Colors.deepOrange);
    });

    test('successGreen has correct value', () {
      expect(AppColors.successGreen.value, 0xFF4CAF50);
    });
  });
}
