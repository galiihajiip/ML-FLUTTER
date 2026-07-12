import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/utils/load_state.dart';
import '../../data/models/prediction_result.dart';
import '../../data/services/image_input_service.dart';
import '../controllers/food_recognizer_controller.dart';
import '../widgets/image_source_sheet.dart';
import 'live_camera_page.dart';
import 'prediction_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.controller});

  final FoodRecognizerController controller;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ImageInputService _imageInput = ImageInputService();
  File? _previewImage;
  bool _analyzing = false;
  bool _pickerBusy = false;
  String? _analyzeError;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    if (widget.controller.modelState is Idle<void>) {
      widget.controller.prepareModel();
    }
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  Future<void> _handleChoice(ImageSourceChoice choice) async {
    if (_pickerBusy) return; // guard against double-tap re-entering the
    // picker/cropper plugins, which can crash if a second native activity
    // is launched before the first one's result has been delivered.
    setState(() => _pickerBusy = true);
    try {
      if (choice == ImageSourceChoice.liveScan) {
        final result = await Navigator.of(context).push<LiveScanResult>(
          MaterialPageRoute(
            builder: (_) =>
                LiveCameraPage(repository: widget.controller.repository),
          ),
        );
        if (result != null && mounted) {
          _navigateToPrediction(result.imageFile, result.prediction);
        }
        return;
      }

      try {
        final picked = choice == ImageSourceChoice.camera
            ? await _imageInput.pickFromCamera()
            : await _imageInput.pickFromGallery();
        if (picked == null || !mounted) return; // user cancelled

        final cropped = await _imageInput.crop(picked);
        if (cropped == null || !mounted) return; // user cancelled crop

        setState(() {
          _previewImage = cropped;
          _analyzeError = null;
        });
        await _analyze(cropped);
      } catch (e) {
        if (!mounted) return;
        setState(() => _analyzeError = e.toString());
      }
    } finally {
      if (mounted) setState(() => _pickerBusy = false);
    }
  }

  Future<void> _analyze(File image) async {
    if (widget.controller.modelState is! Success<void>) {
      setState(() => _analyzeError = 'Model belum siap. Coba lagi sebentar.');
      return;
    }
    setState(() {
      _analyzing = true;
      _analyzeError = null;
    });
    try {
      final prediction = await widget.controller.repository.classifyImageFile(
        image,
      );
      if (!mounted) return;
      _navigateToPrediction(image, prediction);
    } catch (e) {
      if (!mounted) return;
      setState(() => _analyzeError = e.toString());
    } finally {
      if (mounted) setState(() => _analyzing = false);
    }
  }

  void _navigateToPrediction(File image, PredictionResult prediction) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PredictionPage(
          repository: widget.controller.repository,
          args: PredictionPageArguments(
            imageFile: image,
            prediction: prediction,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final modelState = widget.controller.modelState;
    return Scaffold(
      appBar: AppBar(title: const Text('Food Recognizer')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _ModelStatusBanner(
                      state: modelState,
                      onRetry: () => widget.controller.prepareModel(),
                    ),
                    const SizedBox(height: 16),
                    AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Theme.of(context).dividerColor,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        width: double.infinity,
                        child: _previewImage != null
                            ? Image.file(_previewImage!, fit: BoxFit.cover)
                            : const Center(
                                child: Icon(Icons.image_outlined, size: 64),
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_analyzing) const CircularProgressIndicator(),
                    if (_analyzeError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          _analyzeError!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    FilledButton.icon(
                      onPressed:
                          modelState is Success<void> &&
                              !_analyzing &&
                              !_pickerBusy
                          ? () async {
                              final choice = await showImageSourceSheet(
                                context,
                              );
                              if (choice != null) await _handleChoice(choice);
                            }
                          : null,
                      icon: const Icon(Icons.add_a_photo),
                      label: const Text('Analyze Food'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ModelStatusBanner extends StatelessWidget {
  const _ModelStatusBanner({required this.state, required this.onRetry});

  final LoadState<void> state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      Idle<void>() => const SizedBox.shrink(),
      Loading<void>() => const Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 8),
          Text('Preparing model...'),
        ],
      ),
      Success<void>() => const SizedBox.shrink(),
      Empty<void>() => const SizedBox.shrink(),
      Failure<void>(:final message) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    };
  }
}
