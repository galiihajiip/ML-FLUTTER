import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/api_endpoints.dart';
import '../../core/error/app_exception.dart';
import '../../core/utils/label_normalizer.dart';
import '../models/meal.dart';

/// Queries TheMealDB for a recipe matching a predicted food label. Injected
/// [http.Client] so it can be mocked in tests.
class MealDbService {
  MealDbService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Returns null if no recipe was found after trying all fallback
  /// candidates (this is a legitimate empty result, not an error).
  Future<Meal?> findMealForLabel(String label) async {
    for (final query in LabelNormalizer.candidates(label)) {
      final meal = await _search(query);
      if (meal != null) return meal;
    }
    return null;
  }

  Future<Meal?> _search(String query) async {
    final uri = ApiEndpoints.mealDbSearch(query);
    http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 10));
    } catch (e) {
      throw MealDbException('Failed to reach TheMealDB: $e');
    }

    if (response.statusCode != 200) {
      throw MealDbException(
        'TheMealDB returned status ${response.statusCode}.',
      );
    }

    Map<String, dynamic> decoded;
    try {
      decoded = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (e) {
      throw MealDbException('TheMealDB returned invalid JSON.');
    }

    final meals = decoded['meals'];
    if (meals == null || meals is! List || meals.isEmpty) {
      return null;
    }

    return Meal.fromJson(meals.first as Map<String, dynamic>);
  }
}
