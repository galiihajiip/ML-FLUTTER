import 'package:flutter/material.dart';

import '../../core/utils/load_state.dart';
import '../../data/models/meal.dart';
import 'async_state_view.dart';

class RecipeSection extends StatelessWidget {
  const RecipeSection({super.key, required this.state});

  final LoadState<Meal?> state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Recipe (TheMealDB)', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        AsyncStateView<Meal?>(
          state: state,
          loadingLabel: 'Loading recipe...',
          emptyLabel: 'No matching recipe found on TheMealDB.',
          onSuccess: (meal) {
            if (meal == null) {
              return const Text('No matching recipe found on TheMealDB.');
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal.name, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                if (meal.thumbnailUrl.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      meal.thumbnailUrl,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const SizedBox(
                          height: 180,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      },
                      errorBuilder: (context, error, stack) => const SizedBox(
                        height: 180,
                        child: Center(child: Icon(Icons.broken_image)),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Text('Ingredients', style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                ...meal.ingredients.map((i) => Text('• $i')),
                const SizedBox(height: 12),
                Text('Instructions', style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(meal.instructions),
              ],
            );
          },
        ),
      ],
    );
  }
}
