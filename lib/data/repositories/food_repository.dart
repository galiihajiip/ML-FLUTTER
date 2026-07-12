import 'dart:io';
import 'dart:typed_data';

import '../models/meal.dart';
import '../models/nutrition_info.dart';
import '../models/prediction_result.dart';
import '../services/local_model_service.dart';
import '../services/food_classifier_service.dart';
import '../services/gemini_nutrition_service.dart';
import '../services/inference_worker.dart';
import '../services/mealdb_service.dart';

/// Orchestrates the model lifecycle and the three independent data sources
/// (classifier, MealDB, Gemini) behind a single entry point for the
/// presentation layer.
class FoodRepository {
  FoodRepository({
    LocalModelService? modelService,
    FoodClassifierService? classifierService,
    InferenceWorker? worker,
    MealDbService? mealDbService,
    GeminiNutritionService? geminiService,
  }) : _modelService = modelService ?? LocalModelService(),
       _classifierService = classifierService ?? FoodClassifierService(),
       _worker = worker ?? InferenceWorker(),
       _mealDbService = mealDbService ?? MealDbService(),
       _geminiService = geminiService ?? GeminiNutritionService();

  final LocalModelService _modelService;
  final FoodClassifierService _classifierService;
  final InferenceWorker _worker;
  final MealDbService _mealDbService;
  final GeminiNutritionService _geminiService;

  bool _ready = false;
  bool get isReady => _ready;
  bool get isGeminiConfigured => _geminiService.isConfigured;

  /// Loads the bundled model, loads labels, and starts the background
  /// inference isolate. Must complete before any inference call.
  Future<void> prepareModel() async {
    final modelFile = await _modelService.getModelFile();
    final labels = await _classifierService.loadLabels();
    await _worker.start(modelFile.path, labels);
    _ready = true;
  }

  Future<PredictionResult> classifyImageFile(File file) async {
    final bytes = await file.readAsBytes();
    return _worker.inferStaticImageBytes(Uint8List.fromList(bytes));
  }

  /// Returns null if the worker is currently busy with another frame; the
  /// caller (live camera page) should simply drop the frame in that case.
  Future<PredictionResult>? classifyFrame({
    required List<Uint8List> planeBytes,
    required List<int> planeBytesPerRow,
    required int width,
    required int height,
    required bool isYuv,
  }) {
    return _worker.tryInferFrame(
      planeBytes: planeBytes,
      planeBytesPerRow: planeBytesPerRow,
      width: width,
      height: height,
      isYuv: isYuv,
    );
  }

  Future<Meal?> fetchRecipe(String label) =>
      _mealDbService.findMealForLabel(label);

  Future<NutritionInfo> fetchNutrition(String label) =>
      _geminiService.getNutrition(label);

  void dispose() => _worker.dispose();
}
