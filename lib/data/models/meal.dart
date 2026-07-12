import 'ingredient.dart';

class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.thumbnailUrl,
    required this.instructions,
    required this.ingredients,
  });

  final String id;
  final String name;
  final String thumbnailUrl;
  final String instructions;
  final List<Ingredient> ingredients;

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = (json['strIngredient$i'] as String?)?.trim() ?? '';
      final measure = (json['strMeasure$i'] as String?)?.trim() ?? '';
      if (name.isEmpty) continue;
      ingredients.add(Ingredient(name: name, measure: measure));
    }

    return Meal(
      id: (json['idMeal'] as String?) ?? '',
      name: (json['strMeal'] as String?)?.trim() ?? 'Unknown meal',
      thumbnailUrl: (json['strMealThumb'] as String?)?.trim() ?? '',
      instructions: (json['strInstructions'] as String?)?.trim() ?? '',
      ingredients: ingredients,
    );
  }
}
