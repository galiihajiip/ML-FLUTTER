import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../../core/config/app_config.dart';
import '../../core/error/app_exception.dart';
import '../../core/utils/image_orientation.dart';
import '../models/prediction_result.dart';

/// A single still-image inference request sent to the background isolate.
class _StaticInferenceRequest {
  _StaticInferenceRequest(this.requestId, this.bytes);
  final int requestId;
  final TransferableTypedData bytes;
}

/// A single camera-frame inference request. Camera planes are copied into
/// plain byte buffers before crossing the isolate boundary, since
/// [CameraImage] itself is not sendable.
class _FrameInferenceRequest {
  _FrameInferenceRequest({
    required this.requestId,
    required this.planeBytes,
    required this.planeBytesPerRow,
    required this.width,
    required this.height,
    required this.isYuv,
  });

  final int requestId;
  final List<TransferableTypedData> planeBytes;
  final List<int> planeBytesPerRow;
  final int width;
  final int height;
  final bool isYuv;
}

class _InitRequest {
  _InitRequest(this.modelPath, this.labels);
  final String modelPath;
  final List<String> labels;
}

class _InferenceResponse {
  _InferenceResponse.success(
    this.requestId,
    this.label,
    this.confidence,
    this.classIndex,
    this.inferenceMicros,
  ) : errorMessage = null;
  _InferenceResponse.error(this.requestId, this.errorMessage)
    : label = null,
      confidence = null,
      classIndex = null,
      inferenceMicros = null;

  final int requestId;
  final String? label;
  final double? confidence;
  final int? classIndex;
  final int? inferenceMicros;
  final String? errorMessage;
}

class _InitAck {
  _InitAck.ok() : errorMessage = null;
  _InitAck.error(this.errorMessage);
  final String? errorMessage;
}

/// Runs food classifier inference on a long-lived background [Isolate], so
/// the UI isolate never blocks on decoding/resizing/tensor math. The same
/// worker serves both static-image requests and live camera frames; only
/// one request is in flight at a time, and stale responses (from a page
/// that has since been closed) are simply ignored by the caller via
/// request IDs.
class InferenceWorker {
  Isolate? _isolate;
  SendPort? _sendPort;
  final ReceivePort _receivePort = ReceivePort();
  StreamSubscription? _sub;

  int _requestCounter = 0;
  bool _busy = false;
  Completer<void>? _initCompleter;
  final Map<int, Completer<PredictionResult>> _pending = {};

  bool get isBusy => _busy;

  Future<void> start(String modelPath, List<String> labels) async {
    _initCompleter = Completer<void>();
    _isolate = await Isolate.spawn(_isolateMain, _receivePort.sendPort);

    _sub = _receivePort.listen((message) {
      if (message is SendPort) {
        _sendPort = message;
        _sendPort!.send(_InitRequest(modelPath, labels));
        return;
      }
      if (message is _InitAck) {
        if (message.errorMessage == null) {
          _initCompleter?.complete();
        } else {
          _initCompleter?.completeError(
            InferenceException(message.errorMessage!),
          );
        }
        return;
      }
      if (message is _InferenceResponse) {
        _busy = false;
        final completer = _pending.remove(message.requestId);
        if (completer == null) return; // stale/discarded response
        if (message.errorMessage != null) {
          completer.completeError(InferenceException(message.errorMessage!));
        } else {
          completer.complete(
            PredictionResult(
              label: message.label!,
              confidence: message.confidence!,
              classIndex: message.classIndex!,
              inferenceTime: Duration(microseconds: message.inferenceMicros!),
            ),
          );
        }
      }
    });

    await _initCompleter!.future;
  }

  Future<PredictionResult> inferStaticImageBytes(Uint8List bytes) {
    if (_sendPort == null) {
      throw const InferenceException('Inference worker not started.');
    }
    final requestId = ++_requestCounter;
    final completer = Completer<PredictionResult>();
    _pending[requestId] = completer;
    _busy = true;
    _sendPort!.send(
      _StaticInferenceRequest(
        requestId,
        TransferableTypedData.fromList([bytes]),
      ),
    );
    return completer.future;
  }

  /// Returns null immediately (without queuing) if the worker is already
  /// processing a request, so the camera stream can simply drop the frame.
  Future<PredictionResult>? tryInferFrame({
    required List<Uint8List> planeBytes,
    required List<int> planeBytesPerRow,
    required int width,
    required int height,
    required bool isYuv,
  }) {
    if (_busy || _sendPort == null) return null;
    final requestId = ++_requestCounter;
    final completer = Completer<PredictionResult>();
    _pending[requestId] = completer;
    _busy = true;
    _sendPort!.send(
      _FrameInferenceRequest(
        requestId: requestId,
        planeBytes: planeBytes
            .map((b) => TransferableTypedData.fromList([b]))
            .toList(),
        planeBytesPerRow: planeBytesPerRow,
        width: width,
        height: height,
        isYuv: isYuv,
      ),
    );
    return completer.future;
  }

  void dispose() {
    _sendPort?.send('shutdown');
    _sub?.cancel();
    _receivePort.close();
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _sendPort = null;
    for (final c in _pending.values) {
      if (!c.isCompleted) {
        c.completeError(const InferenceException('Worker disposed.'));
      }
    }
    _pending.clear();
  }
}

// --------------------------------------------------------------------------
// Isolate entry point and internal state. Everything below this line runs
// on the background isolate, not the UI isolate.
// --------------------------------------------------------------------------

void _isolateMain(SendPort mainSendPort) {
  final receivePort = ReceivePort();
  mainSendPort.send(receivePort.sendPort);

  Interpreter? interpreter;
  List<String> labels = const [];
  int outputSize = 0;
  bool inputIsFloat = true;
  bool outputIsFloat = true;
  double outputScale = 1.0;
  int outputZeroPoint = 0;

  receivePort.listen((message) async {
    if (message is _InitRequest) {
      try {
        interpreter = Interpreter.fromFile(File(message.modelPath));
        final inputTensor = interpreter!.getInputTensor(0);
        final outputTensor = interpreter!.getOutputTensor(0);
        inputIsFloat = inputTensor.type.toString().toLowerCase().contains(
          'float32',
        );
        outputIsFloat = outputTensor.type.toString().toLowerCase().contains(
          'float32',
        );
        if (!outputIsFloat) {
          outputScale = outputTensor.params.scale;
          outputZeroPoint = outputTensor.params.zeroPoint;
          // A scale of 0 means the tensor carries no quantization metadata;
          // treat raw values as already-normalized 0-255 in that case.
          if (outputScale == 0) {
            outputScale = 1 / 255;
            outputZeroPoint = 0;
          }
        }

        final outShape = outputTensor.shape;
        outputSize = outShape.last;

        final rawLabels = message.labels;
        if (outputSize == rawLabels.length) {
          labels = rawLabels;
        } else if (outputSize == rawLabels.length - 1 &&
            rawLabels.first == '__background__') {
          labels = rawLabels.sublist(1);
        } else {
          mainSendPort.send(
            _InitAck.error(
              'Model output length ($outputSize) incompatible with label count '
              '(${rawLabels.length}).',
            ),
          );
          return;
        }
        mainSendPort.send(_InitAck.ok());
      } catch (e) {
        mainSendPort.send(
          _InitAck.error('Failed to initialize interpreter: $e'),
        );
      }
      return;
    }

    if (message == 'shutdown') {
      interpreter?.close();
      receivePort.close();
      return;
    }

    if (interpreter == null) return;

    if (message is _StaticInferenceRequest) {
      try {
        final bytes = message.bytes.materialize().asUint8List();
        final decoded = decodeAndOrient(bytes);
        if (decoded == null) {
          mainSendPort.send(
            _InferenceResponse.error(
              message.requestId,
              'Could not decode image.',
            ),
          );
          return;
        }
        final square = centerCropSquareResize(
          decoded,
          AppConfig.modelInputSize,
        );
        final result = _runInference(
          interpreter!,
          square,
          labels,
          inputIsFloat,
          outputIsFloat,
          outputScale,
          outputZeroPoint,
        );
        mainSendPort.send(
          _InferenceResponse.success(
            message.requestId,
            result.$1,
            result.$2,
            result.$3,
            result.$4,
          ),
        );
      } catch (e) {
        mainSendPort.send(
          _InferenceResponse.error(message.requestId, e.toString()),
        );
      }
      return;
    }

    if (message is _FrameInferenceRequest) {
      try {
        final image = _convertFrameToImage(message);
        final square = centerCropSquareResize(image, AppConfig.modelInputSize);
        final result = _runInference(
          interpreter!,
          square,
          labels,
          inputIsFloat,
          outputIsFloat,
          outputScale,
          outputZeroPoint,
        );
        mainSendPort.send(
          _InferenceResponse.success(
            message.requestId,
            result.$1,
            result.$2,
            result.$3,
            result.$4,
          ),
        );
      } catch (e) {
        mainSendPort.send(
          _InferenceResponse.error(message.requestId, e.toString()),
        );
      }
    }
  });
}

(String, double, int, int) _runInference(
  Interpreter interpreter,
  img.Image square,
  List<String> labels,
  bool inputIsFloat,
  bool outputIsFloat,
  double outputScale,
  int outputZeroPoint,
) {
  final sw = Stopwatch()..start();
  final size = AppConfig.modelInputSize;

  // The output tensor's element type must match what the interpreter is
  // told to fill: a quantized (uint8/int8) model's output tensor rejects a
  // pre-allocated List<double> buffer at runtime.
  final List<List<num>> output = outputIsFloat
      ? List.generate(1, (_) => List<double>.filled(labels.length, 0.0))
      : List.generate(1, (_) => List<int>.filled(labels.length, 0));

  if (inputIsFloat) {
    final input = List.generate(
      1,
      (_) => List.generate(
        size,
        (y) => List.generate(size, (x) {
          final pixel = square.getPixel(x, y);
          return [pixel.r.toDouble(), pixel.g.toDouble(), pixel.b.toDouble()];
        }),
      ),
    );
    interpreter.run(input, output);
  } else {
    final input = List.generate(
      1,
      (_) => List.generate(
        size,
        (y) => List.generate(size, (x) {
          final pixel = square.getPixel(x, y);
          return [pixel.r.toInt(), pixel.g.toInt(), pixel.b.toInt()];
        }),
      ),
    );
    interpreter.run(input, output);
  }

  sw.stop();

  // Dequantize into comparable, normalized doubles when the output tensor
  // is quantized; float32 outputs are used as-is.
  final rawScores = output[0];
  final scores = outputIsFloat
      ? rawScores.map((v) => v.toDouble()).toList()
      : rawScores
            .map((v) => (v.toInt() - outputZeroPoint) * outputScale)
            .toList();

  var bestIndex = 0;
  var bestScore = scores[0];
  for (var i = 1; i < scores.length; i++) {
    if (scores[i] > bestScore) {
      bestScore = scores[i];
      bestIndex = i;
    }
  }

  final label = bestIndex < labels.length ? labels[bestIndex] : 'Unknown';
  return (label, bestScore.toDouble(), bestIndex, sw.elapsedMicroseconds);
}

img.Image _convertFrameToImage(_FrameInferenceRequest req) {
  if (!req.isYuv) {
    // BGRA8888 (iOS) single-plane frame.
    final bytes = req.planeBytes[0].materialize().asUint8List();
    return img.Image.fromBytes(
      width: req.width,
      height: req.height,
      bytes: bytes.buffer,
      order: img.ChannelOrder.bgra,
    );
  }

  // Android YUV420 -> RGB conversion.
  final yPlane = req.planeBytes[0].materialize().asUint8List();
  final uPlane = req.planeBytes[1].materialize().asUint8List();
  final vPlane = req.planeBytes[2].materialize().asUint8List();
  final yRowStride = req.planeBytesPerRow[0];
  final uvRowStride = req.planeBytesPerRow[1];
  const uvPixelStride = 2;

  final image = img.Image(width: req.width, height: req.height);

  for (var y = 0; y < req.height; y++) {
    for (var x = 0; x < req.width; x++) {
      final yIndex = y * yRowStride + x;
      final uvIndex = (y ~/ 2) * uvRowStride + (x ~/ 2) * uvPixelStride;

      if (yIndex >= yPlane.length ||
          uvIndex >= uPlane.length ||
          uvIndex >= vPlane.length) {
        continue;
      }

      final yVal = yPlane[yIndex];
      final uVal = uPlane[uvIndex];
      final vVal = vPlane[uvIndex];

      final r = (yVal + 1.370705 * (vVal - 128)).clamp(0, 255).toInt();
      final g = (yVal - 0.337633 * (uVal - 128) - 0.698001 * (vVal - 128))
          .clamp(0, 255)
          .toInt();
      final b = (yVal + 1.732446 * (uVal - 128)).clamp(0, 255).toInt();

      image.setPixelRgb(x, y, r, g, b);
    }
  }

  return image;
}
