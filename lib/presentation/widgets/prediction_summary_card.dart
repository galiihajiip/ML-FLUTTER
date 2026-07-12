import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../data/models/prediction_result.dart';

class PredictionSummaryCard extends StatelessWidget {
  const PredictionSummaryCard({
    super.key,
    required this.imageFile,
    required this.prediction,
  });

  final File imageFile;
  final PredictionResult prediction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Image.file(imageFile, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(prediction.label, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text('Confidence: ${prediction.confidencePercentText}'),
                if (prediction.confidence <
                    AppConfig.lowConfidenceThreshold) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Hasil belum meyakinkan. Coba ambil foto makanan dengan '
                      'pencahayaan dan framing yang lebih jelas.',
                      style: TextStyle(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
