/// Constants specific to the Gemini AI integration.
class GeminiConstants {
  GeminiConstants._();

  /// Gemini model identifier used for nutrition estimation.
  static const String modelId = 'gemini-2.0-flash';

  /// Maximum time to wait for a Gemini response.
  static const Duration requestTimeout = Duration(seconds: 20);

  /// Maximum number of retry attempts for a failed Gemini request.
  static const int maxRetries = 1;
}
