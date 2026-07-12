import 'package:flutter/material.dart';

import '../../core/utils/load_state.dart';

/// Renders one of Idle/Loading/Success/Empty/Failure without callers having
/// to repeat the same switch-on-type boilerplate everywhere.
class AsyncStateView<T> extends StatelessWidget {
  const AsyncStateView({
    super.key,
    required this.state,
    required this.onSuccess,
    this.loadingLabel = 'Loading...',
    this.emptyLabel = 'No data found.',
    this.idle,
  });

  final LoadState<T> state;
  final Widget Function(T data) onSuccess;
  final String loadingLabel;
  final String emptyLabel;
  final Widget? idle;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      Idle<T>() => idle ?? const SizedBox.shrink(),
      Loading<T>() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Text(loadingLabel),
          ],
        ),
      ),
      Success<T>(:final data) => onSuccess(data),
      Empty<T>() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(emptyLabel, style: Theme.of(context).textTheme.bodyMedium),
      ),
      Failure<T>(:final message) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          message,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
    };
  }
}
