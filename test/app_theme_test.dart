import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_recognizer_app/core/config/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('light theme uses Material 3', () {
      expect(AppTheme.light.useMaterial3, isTrue);
    });
    test('dark theme brightness is dark', () {
      expect(AppTheme.dark.brightness, Brightness.dark);
    });
    test('light theme brightness is light', () {
      expect(AppTheme.light.brightness, Brightness.light);
    });
  });
}
