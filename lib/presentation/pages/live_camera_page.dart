import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/config/app_config.dart';
import '../../data/models/prediction_result.dart';
import '../../data/repositories/food_repository.dart';

class LiveScanResult {
  const LiveScanResult(this.imageFile, this.prediction);
  final File imageFile;
  final PredictionResult prediction;
}

/// Real-time food recognition using the device camera stream. Frames are
/// throttled and only ever processed one-at-a-time by the shared inference
/// worker; the user confirms a stabilized result to proceed.
class LiveCameraPage extends StatefulWidget {
  const LiveCameraPage({super.key, required this.repository});

  final FoodRepository repository;

  @override
  State<LiveCameraPage> createState() => _LiveCameraPageState();
}

class _LiveCameraPageState extends State<LiveCameraPage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  String? _initError;

  PredictionResult? _lastResult;
  final List<String> _recentLabels = [];
  DateTime _lastInferenceAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _streaming = false;
  bool _confirming = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _initError = 'No camera available on this device.');
        return;
      }
      final rear = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        rear,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.yuv420
            : ImageFormatGroup.bgra8888,
      );
      await controller.initialize();
      if (!mounted) return;
      setState(() => _controller = controller);
      await controller.startImageStream(_onFrame);
      _streaming = true;
    } on CameraException catch (e) {
      setState(() => _initError = 'Camera error: ${e.description ?? e.code}');
    } catch (e) {
      setState(() => _initError = 'Failed to start camera: $e');
    }
  }

  void _onFrame(CameraImage image) {
    if (_confirming) return;
    final now = DateTime.now();
    if (now.difference(_lastInferenceAt) < AppConfig.liveInferenceInterval) {
      return;
    }
    _lastInferenceAt = now;

    final isYuv = image.format.group == ImageFormatGroup.yuv420;
    final planeBytes = image.planes
        .map((p) => Uint8List.fromList(p.bytes))
        .toList();
    final planeStrides = image.planes.map((p) => p.bytesPerRow).toList();

    final future = widget.repository.classifyFrame(
      planeBytes: planeBytes,
      planeBytesPerRow: planeStrides,
      width: image.width,
      height: image.height,
      isYuv: isYuv,
    );
    if (future == null) return; // worker busy, drop this frame

    future
        .then((result) {
          if (!mounted || _confirming) return;
          setState(() {
            _lastResult = result;
            _recentLabels.add(result.label);
            if (_recentLabels.length > AppConfig.stableResultStreak) {
              _recentLabels.removeAt(0);
            }
          });
        })
        .catchError((_) {
          // Drop failed frames silently; live stream keeps going.
        });
  }

  bool get _isStable =>
      _recentLabels.length >= AppConfig.stableResultStreak &&
      _recentLabels.toSet().length == 1 &&
      _lastResult != null &&
      !_lastResult!.isLowConfidence;

  Future<void> _confirmResult() async {
    if (_lastResult == null || _controller == null) return;
    setState(() => _confirming = true);
    try {
      await _controller!.stopImageStream();
      _streaming = false;
      final xfile = await _controller!.takePicture();
      final dir = await getTemporaryDirectory();
      final savedPath = p.join(
        dir.path,
        'live_scan_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      final saved = await File(xfile.path).copy(savedPath);
      if (!mounted) return;
      Navigator.of(context).pop(LiveScanResult(saved, _lastResult!));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _confirming = false;
        _initError = 'Failed to capture frame: $e';
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _disposeCamera();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _disposeCamera() async {
    final controller = _controller;
    _controller = null;
    if (controller == null) return;
    if (_streaming) {
      try {
        await controller.stopImageStream();
      } catch (_) {}
      _streaming = false;
    }
    await controller.dispose();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeCamera();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: _initError != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    _initError!,
                    style: const TextStyle(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : _controller == null || !_controller!.value.isInitialized
            ? const Center(child: CircularProgressIndicator())
            : Stack(
                fit: StackFit.expand,
                children: [
                  CameraPreview(_controller!),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 24,
                    child: Column(
                      children: [
                        if (_lastResult != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  _lastResult!.label,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                  ),
                                ),
                                Text(
                                  _lastResult!.confidencePercentText,
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _isStable && !_confirming
                              ? _confirmResult
                              : null,
                          child: _confirming
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Gunakan Hasil'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
