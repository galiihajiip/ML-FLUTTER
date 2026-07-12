/// Base class for all app-specific exceptions so UI layers can pattern-match
/// on a known, bounded set of failure types instead of raw exceptions.
sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

class ModelDownloadException extends AppException {
  const ModelDownloadException(super.message);
}

class ModelCompatibilityException extends AppException {
  const ModelCompatibilityException(super.message);
}

class InferenceException extends AppException {
  const InferenceException(super.message);
}

class ImageSourceException extends AppException {
  const ImageSourceException(super.message);
}

class CameraUnavailableException extends AppException {
  const CameraUnavailableException(super.message);
}

class MealDbException extends AppException {
  const MealDbException(super.message);
}

class GeminiException extends AppException {
  const GeminiException(super.message);
}
