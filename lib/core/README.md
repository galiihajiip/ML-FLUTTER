# Core Layer

Cross-cutting concerns shared by the entire application.

## config/
- AppConfig — Central constants (thresholds, keys, paths)
- ApiEndpoints — URL builders for external APIs
- AppColors, AppDimensions, AppStrings — UI constants
- AppTheme — Material 3 theme configuration
- GeminiConstants, MealDbConstants, InferenceConstants, ImageConstants — Integration settings

## error/
- AppException (sealed) — Base for all domain errors
- Subclasses: ModelDownloadException, ModelCompatibilityException,
  InferenceException, ImageSourceException, CameraUnavailableException,
  MealDbException, GeminiException

## utils/
- LoadState (sealed) — Typed async states (Idle, Loading, Success, Empty, Failure)
- LabelNormalizer — ML label to API query normalization
- image_orientation.dart — EXIF-aware decode + center-crop-resize
- StringX, DurationFormatter, NutritionFormatter, ConfidenceFormatter — Extensions
