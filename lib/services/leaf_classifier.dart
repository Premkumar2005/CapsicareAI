import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import '../models/prediction_model.dart';
import 'cam_service.dart';

class LeafClassifier {
  static const int imageSize = 224;

  Interpreter? _interpreter;
  List<String> _labels = [];
  final CamService _camService = CamService();

  Future<void> load() async {
    // Load labels in the exact order used during training.
    final labelsText = await rootBundle.loadString('assets/models/labels.txt');

    _labels = labelsText
        .split(RegExp(r'\r?\n'))
        .map((label) => label.trim())
        .where((label) => label.isNotEmpty)
        .toList();

    // Load the TensorFlow Lite classification model.
    _interpreter = await Interpreter.fromAsset(
      'assets/models/capsicare_model.tflite',
    );

    // Verify model dimensions.
    final inputShape = _interpreter!.getInputTensor(0).shape;
    final outputShape = _interpreter!.getOutputTensor(0).shape;

    if (inputShape.length != 4 ||
        inputShape[1] != imageSize ||
        inputShape[2] != imageSize ||
        inputShape[3] != 3) {
      throw StateError('Unexpected model input shape: $inputShape');
    }

    if (outputShape.last != _labels.length) {
      throw StateError(
        'Model output and labels do not match. '
        'Output: $outputShape, labels: ${_labels.length}',
      );
    }

    // Load CAM Feature Extractor for Explainable AI
    await _camService.load();
  }

  bool _checkIsLikelyNonLeaf(img.Image image) {
    int plantColorPixels = 0;
    int totalSampled = 0;
    double sumGreen = 0;
    double sumSqGreen = 0;

    // Sample a 32x32 grid across the 224x224 image
    const step = 7;
    for (int y = 0; y < image.height; y += step) {
      for (int x = 0; x < image.width; x += step) {
        final pixel = image.getPixel(x, y);
        final r = pixel.r.toDouble();
        final g = pixel.g.toDouble();
        final b = pixel.b.toDouble();

        sumGreen += g;
        sumSqGreen += g * g;
        totalSampled++;

        // Heuristics for plant tissue:
        // 1. Healthy green foliage: g > r * 0.9 && g > b * 1.05
        // 2. Yellowing / Chlorosis: r > 100 && g > 100 && b < g * 0.85
        // 3. Necrotic brown foliar lesions: r > 50 && g > 30 && b < 70 && r > b * 1.2
        final isGreen = g > (r * 0.85) && g > (b * 1.02);
        final isYellow = r > 90 && g > 80 && b < (g * 0.8);
        final isBrown = r > 40 && g > 25 && b < 80 && r > (b * 1.15);

        if (isGreen || isYellow || isBrown) {
          plantColorPixels++;
        }
      }
    }

    if (totalSampled == 0) return true;

    final meanGreen = sumGreen / totalSampled;
    final varianceGreen = (sumSqGreen / totalSampled) - (meanGreen * meanGreen);
    final stdDevGreen = varianceGreen > 0 ? math.sqrt(varianceGreen) : 0;

    // Solid monochromatic images (walls, blank paper) have near zero variance
    if (stdDevGreen < 6.0) return true;

    // If less than 12% of the image has plant-like chromatic features, flag as unsupported
    final plantFraction = plantColorPixels / totalSampled;
    return plantFraction < 0.12;
  }

  Future<LeafPrediction> predict(
    Uint8List imageBytes, {
    img.Image? preResizedImage,
  }) async {
    if (_interpreter == null) {
      throw StateError('AI model is not loaded.');
    }

    final img.Image resizedImage;
    final bool isLikelyNonLeaf;

    if (preResizedImage != null &&
        preResizedImage.width == imageSize &&
        preResizedImage.height == imageSize) {
      // Re-use pre-processed 224x224 image directly from CapsicumLeafValidator
      resizedImage = preResizedImage;
      // Since it already passed the primary neural CapsicumLeafValidator, it is validated
      isLikelyNonLeaf = false;
    } else {
      // Decode, bake EXIF orientation, center-crop, and resize if not provided pre-resized
      final decodedImage = img.decodeImage(imageBytes);

      if (decodedImage == null) {
        throw const FormatException('Unable to read this image.');
      }

      final orientedImage = img.bakeOrientation(decodedImage);
      final cropSize = math.min(orientedImage.width, orientedImage.height);
      final xOffset = (orientedImage.width - cropSize) ~/ 2;
      final yOffset = (orientedImage.height - cropSize) ~/ 2;
      final squareImage = img.copyCrop(
        orientedImage,
        x: xOffset,
        y: yOffset,
        width: cropSize,
        height: cropSize,
      );

      resizedImage = img.copyResize(
        squareImage,
        width: imageSize,
        height: imageSize,
        interpolation: img.Interpolation.linear,
      );

      // Legacy fallback heuristic only when called without external validator
      isLikelyNonLeaf = _checkIsLikelyNonLeaf(resizedImage);
    }

    // Prepare RGB float32 input.
    // Pixel values remain in the 0-255 range (rescaling layer is in model).
    final input = [
      List.generate(
        imageSize,
        (y) => List.generate(imageSize, (x) {
          final pixel = resizedImage.getPixel(x, y);

          return [pixel.r.toDouble(), pixel.g.toDouble(), pixel.b.toDouble()];
        }),
      ),
    ];

    // Prepare output buffer: [1, 6].
    final output = [List<double>.filled(_labels.length, 0.0)];

    // Run AI inference.
    _interpreter!.run(input, output);

    final scores = output[0];

    // Find the class with the highest model score.
    int bestIndex = 0;
    for (int i = 1; i < scores.length; i++) {
      if (scores[i] > scores[bestIndex]) {
        bestIndex = i;
      }
    }

    final predictedLabel = _labels[bestIndex];

    final Map<String, double> classProbabilities = {};
    for (int i = 0; i < _labels.length; i++) {
      classProbabilities[_labels[i]] = scores[i].clamp(0.0, 1.0).toDouble();
    }

    // Generate explainability heatmap (CAM / Grad-CAM equivalent) only for valid leaf images
    Uint8List? heatmapBytes;
    if (!isLikelyNonLeaf) {
      try {
        heatmapBytes = await _camService.generateHeatmapOverlay(
          originalBytes: imageBytes,
          predictedLabel: predictedLabel,
        );
      } catch (e) {
        debugPrint('CAM heatmap generation skipped: $e');
      }
    }

    return LeafPrediction(
      label: predictedLabel,
      score: scores[bestIndex].clamp(0.0, 1.0).toDouble(),
      scores: List<double>.from(scores),
      classProbabilities: classProbabilities,
      heatmapBytes: heatmapBytes,
      isLikelyNonLeaf: isLikelyNonLeaf,
    );
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _camService.dispose();
  }
}
