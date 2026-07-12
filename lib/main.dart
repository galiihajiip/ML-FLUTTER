import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';

/// Firebase is initialized for future use, but nothing in this app's
/// critical path (model loading, MealDB, Gemini) currently depends on it
/// -- see the final report for why Firebase ML custom model hosting
/// couldn't be used as originally planned. A failure here is therefore
/// non-fatal and only logged, rather than blocking the UI.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization failed (non-fatal): $e');
  }

  runApp(const FoodRecognizerApp());
}
