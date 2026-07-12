import '../data/models/nutrition_info.dart';

/// Formats [NutritionInfo] fields into human-readable display strings.
extension NutritionFormatter on NutritionInfo {
  String get caloriesLabel => ' kcal';
  String get carbsLabel => ' g';
  String get fatLabel => ' g';
  String get fiberLabel => ' g';
  String get proteinLabel => ' g';
}
