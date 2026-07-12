import 'dart:io';

import 'package:flutter/material.dart';

import '../../data/repositories/food_repository.dart';
import '../../data/models/prediction_result.dart';
import '../controllers/food_recognizer_controller.dart';
import '../widgets/nutrition_section.dart';
import '../widgets/prediction_summary_card.dart';
import '../widgets/recipe_section.dart';

class PredictionPageArguments {
  const PredictionPageArguments({
    required this.imageFile,
    required this.prediction,
  });

  final File imageFile;
  final PredictionResult prediction;
}

class PredictionPage extends StatefulWidget {
  const PredictionPage({
    super.key,
    required this.repository,
    required this.args,
  });

  final FoodRepository repository;
  final PredictionPageArguments args;

  @override
  State<PredictionPage> createState() => _PredictionPageState();
}

class _PredictionPageState extends State<PredictionPage> {
  late final PredictionPageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PredictionPageController(
      repository: widget.repository,
      imageFile: widget.args.imageFile,
      prediction: widget.args.prediction,
    )..loadAll();
    _controller.addListener(_onChanged);
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prediction Result')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PredictionSummaryCard(
                imageFile: widget.args.imageFile,
                prediction: widget.args.prediction,
              ),
              const SizedBox(height: 20),
              RecipeSection(state: _controller.recipeState),
              const SizedBox(height: 20),
              NutritionSection(state: _controller.nutritionState),
            ],
          ),
        ),
      ),
    );
  }
}
