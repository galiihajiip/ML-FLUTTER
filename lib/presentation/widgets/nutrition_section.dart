import 'package:flutter/material.dart';

import '../../core/utils/load_state.dart';
import '../../data/models/nutrition_info.dart';
import 'async_state_view.dart';

class NutritionSection extends StatelessWidget {
  const NutritionSection({super.key, required this.state});

  final LoadState<NutritionInfo> state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Estimated Nutrition (Gemini)', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        AsyncStateView<NutritionInfo>(
          state: state,
          loadingLabel: 'Estimating nutrition...',
          onSuccess: (info) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _row('Kalori', '${info.calories.toStringAsFixed(0)} kcal'),
              _row(
                'Karbohidrat',
                '${info.carbohydratesGrams.toStringAsFixed(1)} g',
              ),
              _row('Lemak', '${info.fatGrams.toStringAsFixed(1)} g'),
              _row('Serat', '${info.fiberGrams.toStringAsFixed(1)} g'),
              _row('Protein', '${info.proteinGrams.toStringAsFixed(1)} g'),
              const SizedBox(height: 8),
              Text(
                'Estimasi AI untuk satu porsi umum; nilai aktual dapat berbeda.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label), Text(value)],
    ),
  );
}
