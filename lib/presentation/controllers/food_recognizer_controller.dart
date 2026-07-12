import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../core/utils/load_state.dart';
import '../../data/models/meal.dart';
import '../../data/models/nutrition_info.dart';
import '../../data/models/prediction_result.dart';
import '../../data/repositories/food_repository.dart';

/// Top-level app state: model preparation status and the currently
/// selected/analyzed image + prediction. Recipe/nutrition state for a
/// specific prediction lives on [PredictionPageController] instead, since
/// they're scoped to the prediction page's lifetime.
class FoodRecognizerController extends ChangeNotifier {
  FoodRecognizerController({FoodRepository? repository})
    : repository = repository ?? FoodRepository();

  final FoodRepository repository;

  LoadState<void> modelState = const Idle<void>();

  Future<void> prepareModel() async {
    modelState = const Loading<void>();
    notifyListeners();
    try {
      await repository.prepareModel();
      modelState = const Success<void>(null);
    } catch (e) {
      modelState = Failure<void>(e.toString());
    }
    notifyListeners();
  }

  @override
  void dispose() {
    repository.dispose();
    super.dispose();
  }
}

/// Manages recipe + nutrition loading for a single prediction result shown
/// on the prediction page. The two calls run independently so a failure in
/// one never hides data from the other.
class PredictionPageController extends ChangeNotifier {
  PredictionPageController({
    required this.repository,
    required this.imageFile,
    required this.prediction,
  });

  final FoodRepository repository;
  final File imageFile;
  final PredictionResult prediction;

  LoadState<Meal?> recipeState = const Idle<Meal?>();
  LoadState<NutritionInfo> nutritionState = const Idle<NutritionInfo>();

  Future<void> loadAll() async {
    await Future.wait([_loadRecipe(), _loadNutrition()]);
  }

  Future<void> _loadRecipe() async {
    recipeState = const Loading<Meal?>();
    notifyListeners();
    try {
      final meal = await repository.fetchRecipe(prediction.label);
      recipeState = meal == null ? const Empty<Meal?>() : Success<Meal?>(meal);
    } catch (e) {
      recipeState = Failure<Meal?>(e.toString());
    }
    notifyListeners();
  }

  Future<void> _loadNutrition() async {
    nutritionState = const Loading<NutritionInfo>();
    notifyListeners();
    try {
      final info = await repository.fetchNutrition(prediction.label);
      nutritionState = Success<NutritionInfo>(info);
    } catch (e) {
      nutritionState = Failure<NutritionInfo>(e.toString());
    }
    notifyListeners();
  }
}
