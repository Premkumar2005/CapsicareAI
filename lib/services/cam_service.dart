import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class CamService {
  static const int inputSize = 224;
  static const int featureGridSize = 7;
  static const int numChannels = 1280;

  Interpreter? _interpreter;
  List<String> _classes = [];
  List<List<double>> _weights = []; // [1280][numClasses]

  bool get isLoaded => _interpreter != null && _weights.isNotEmpty;

  Future<void> load() async {
    try {
      // 1. Load CAM weights JSON
      final jsonString =
          await rootBundle.loadString('assets/models/cam_weights.json');
      final Map<String, dynamic> data = json.decode(jsonString);

      _classes = List<String>.from(data['classes'] as List);

      final rawWeights = data['channel_class_weights'] as List;
      _weights = rawWeights.map((row) {
        return (row as List).map((val) => (val as num).toDouble()).toList();
      }).toList();

      // 2. Load the Feature Extractor TFLite model
      _interpreter = await Interpreter.fromAsset(
        'assets/models/capsicare_cam_features.tflite',
      );
    } catch (e) {
      // Graceful fallback if CAM features are missing or fail to load
      _interpreter = null;
      _weights = [];
    }
  }

  Future<Uint8List?> generateHeatmapOverlay({
    required Uint8List originalBytes,
    required String predictedLabel,
  }) async {
    if (_interpreter == null || _weights.isEmpty) {
      return null;
    }

    final classIndex = _classes.indexOf(predictedLabel);
    if (classIndex == -1) return null;

    final decoded = img.decodeImage(originalBytes);
    if (decoded == null) return null;

    final oriented = img.bakeOrientation(decoded);
    final cropSize = math.min(oriented.width, oriented.height);
    final xOffset = (oriented.width - cropSize) ~/ 2;
    final yOffset = (oriented.height - cropSize) ~/ 2;
    final square = img.copyCrop(
      oriented,
      x: xOffset,
      y: yOffset,
      width: cropSize,
      height: cropSize,
    );

    // Resize to 224x224 for input
    final resized = img.copyResize(
      square,
      width: inputSize,
      height: inputSize,
      interpolation: img.Interpolation.linear,
    );

    // Prepare float32 input [1, 224, 224, 3] normalized to [-1.0, 1.0] as expected by MobileNetV2
    final input = [
      List.generate(
        inputSize,
        (y) => List.generate(inputSize, (x) {
          final pixel = resized.getPixel(x, y);
          return [
            (pixel.r / 127.5) - 1.0,
            (pixel.g / 127.5) - 1.0,
            (pixel.b / 127.5) - 1.0,
          ];
        }),
      ),
    ];

    // Prepare output tensor [1, 7, 7, 1280]
    final output = [
      List.generate(
        featureGridSize,
        (_) => List.generate(
          featureGridSize,
          (_) => List<double>.filled(numChannels, 0.0),
        ),
      ),
    ];

    _interpreter!.run(input, output);

    final featureMaps = output[0]; // [7, 7, 1280]

    // Calculate CAM: ReLU(sum_k(A_k(x, y) * W_k,c))
    final cam7x7 = List.generate(
      featureGridSize,
      (_) => List<double>.filled(featureGridSize, 0.0),
    );

    double minVal = double.infinity;
    double maxVal = -double.infinity;

    for (int y = 0; y < featureGridSize; y++) {
      for (int x = 0; x < featureGridSize; x++) {
        double sum = 0.0;
        final channelFeatures = featureMaps[y][x];

        for (int k = 0; k < numChannels; k++) {
          sum += channelFeatures[k] * _weights[k][classIndex];
        }

        final reluVal = math.max(0.0, sum);
        cam7x7[y][x] = reluVal;

        if (reluVal < minVal) minVal = reluVal;
        if (reluVal > maxVal) maxVal = reluVal;
      }
    }

    // Normalize 7x7 to [0.0, 1.0] across min..max range
    final range = maxVal - minVal;
    for (int y = 0; y < featureGridSize; y++) {
      for (int x = 0; x < featureGridSize; x++) {
        cam7x7[y][x] =
            range > 1e-6 ? (cam7x7[y][x] - minVal) / range : 0.0;
      }
    }

    // Upscale 7x7 heatmap to oriented image dimensions using bilinear interpolation
    final targetWidth = oriented.width;
    final targetHeight = oriented.height;
    final overlayImage = img.Image.from(oriented);

    for (int py = 0; py < targetHeight; py++) {
      final gy = (py / targetHeight) * (featureGridSize - 1);
      final y0 = gy.floor();
      final y1 = math.min(featureGridSize - 1, y0 + 1);
      final dy = gy - y0;

      for (int px = 0; px < targetWidth; px++) {
        final gx = (px / targetWidth) * (featureGridSize - 1);
        final x0 = gx.floor();
        final x1 = math.min(featureGridSize - 1, x0 + 1);
        final dx = gx - x0;

        // Bilinear interpolation
        final v00 = cam7x7[y0][x0];
        final v10 = cam7x7[y0][x1];
        final v01 = cam7x7[y1][x0];
        final v11 = cam7x7[y1][x1];

        final top = v00 * (1 - dx) + v10 * dx;
        final bottom = v01 * (1 - dx) + v11 * dx;
        final activation = (top * (1 - dy) + bottom * dy).clamp(0.0, 1.0);

        // Convert activation to JET colormap
        final (rMap, gMap, bMap) = _jetColorMap(activation);

        // Classic full CAM overlay layer: continuous gradient across all regions
        final origPixel = overlayImage.getPixel(px, py);
        final alpha = 0.35 + 0.45 * activation; // higher opacity for higher activation

        final blendedR =
            ((origPixel.r * (1 - alpha)) + (rMap * alpha)).round().clamp(0, 255);
        final blendedG =
            ((origPixel.g * (1 - alpha)) + (gMap * alpha)).round().clamp(0, 255);
        final blendedB =
            ((origPixel.b * (1 - alpha)) + (bMap * alpha)).round().clamp(0, 255);

        overlayImage.setPixelRgb(px, py, blendedR, blendedG, blendedB);
      }
    }

    return Uint8List.fromList(img.encodeJpg(overlayImage, quality: 90));
  }

  // JET colormap helper
  (int, int, int) _jetColorMap(double v) {
    double r = 0.0;
    double g = 0.0;
    double b = 0.0;

    if (v < 0.125) {
      r = 0.0;
      g = 0.0;
      b = 0.5 + 4.0 * v;
    } else if (v < 0.375) {
      r = 0.0;
      g = 4.0 * (v - 0.125);
      b = 1.0;
    } else if (v < 0.625) {
      r = 4.0 * (v - 0.375);
      g = 1.0;
      b = 1.0 - 4.0 * (v - 0.375);
    } else if (v < 0.875) {
      r = 1.0;
      g = 1.0 - 4.0 * (v - 0.625);
      b = 0.0;
    } else {
      r = 1.0 - 2.0 * (v - 0.875);
      g = 0.0;
      b = 0.0;
    }

    return (
      (r.clamp(0.0, 1.0) * 255).round(),
      (g.clamp(0.0, 1.0) * 255).round(),
      (b.clamp(0.0, 1.0) * 255).round(),
    );
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
