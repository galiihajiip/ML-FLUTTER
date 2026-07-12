/// Central static configuration constants for the app.
class AppConfig {
  AppConfig._();

  /// Name of the custom model registered in Firebase ML console.
  /// Must exactly match the model uploaded via Firebase Console.
  static const String firebaseModelName = 'food_recognizer_v1';

  static const String labelAssetPath =
      'assets/models/probability-labels-en.txt';

  static const int modelInputSize = 224;

  /// Predictions below this confidence are treated as "not confident enough"
  /// and shown with guidance instead of being asserted as fact. Chosen after
  /// manual testing against the provided food/non-food samples.
  static const double lowConfidenceThreshold = 0.30;

  /// Minimum time between two inference calls on the live camera stream.
  static const Duration liveInferenceInterval = Duration(milliseconds: 700);

  /// Number of consecutive identical top predictions required before a
  /// live-camera result is considered "stable" enough to highlight to the user.
  static const int stableResultStreak = 3;

  /// Compile-time Gemini API key, supplied via:
  /// flutter run --dart-define=GEMINI_API_KEY=xxx
  static const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
}
