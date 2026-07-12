import 'package:flutter/material.dart';

/// Central theme configuration for the app.
/// Avoids scattering Colors.deepOrange and similar magic values across
/// widget files.
class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
    colorSchemeSeed: Colors.deepOrange,
    useMaterial3: true,
    brightness: Brightness.light,
  );

  static ThemeData get dark => ThemeData(
    colorSchemeSeed: Colors.deepOrange,
    useMaterial3: true,
    brightness: Brightness.dark,
  );
}
