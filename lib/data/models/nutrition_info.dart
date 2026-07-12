/// AI-estimated nutrition figures for a single typical serving of a food.
class NutritionInfo {
  const NutritionInfo({
    required this.calories,
    required this.carbohydratesGrams,
    required this.fatGrams,
    required this.fiberGrams,
    required this.proteinGrams,
  });

  final double calories;
  final double carbohydratesGrams;
  final double fatGrams;
  final double fiberGrams;
  final double proteinGrams;

  /// Parses and validates the structured JSON returned by Gemini. Returns
  /// null (rather than substituting zeros) when the payload is malformed,
  /// so callers can distinguish "no data" from "genuinely zero".
  static NutritionInfo? tryParse(Map<String, dynamic> json) {
    double? readNonNegative(String key) {
      final value = json[key];
      if (value is! num) return null;
      final d = value.toDouble();
      if (d.isNaN || d.isInfinite || d < 0) return null;
      return d;
    }

    final calories = readNonNegative('calories');
    final carbs = readNonNegative('carbohydratesGrams');
    final fat = readNonNegative('fatGrams');
    final fiber = readNonNegative('fiberGrams');
    final protein = readNonNegative('proteinGrams');

    if (calories == null ||
        carbs == null ||
        fat == null ||
        fiber == null ||
        protein == null) {
      return null;
    }

    return NutritionInfo(
      calories: calories,
      carbohydratesGrams: carbs,
      fatGrams: fat,
      fiberGrams: fiber,
      proteinGrams: protein,
    );
  }
}
