/// Constants specific to TheMealDB API integration.
class MealDbConstants {
  MealDbConstants._();

  /// Maximum number of fallback queries to attempt before giving up.
  static const int maxFallbackQueries = 3;

  /// Timeout for a single MealDB API request.
  static const Duration requestTimeout = Duration(seconds: 10);
}
