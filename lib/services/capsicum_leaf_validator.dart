import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

/// Encapsulates the output of the binary Capsicum Leaf Validator.
class ValidationResult {
  /// Whether the input image satisfies the acceptance threshold for being a Capsicum leaf.
  final bool isAccepted;

  /// Sigmoid output score for capsicum_leaf (in range [0.0, 1.0]).
  final double score;

  /// Calibrated acceptance threshold used for the decision.
  final double threshold;

  /// Label string: 'capsicum_leaf' if accepted, 'non_capsicum_leaf' if rejected.
  final String label;

  /// Optional error message if validation encountered an issue.
  final String? errorMessage;

  const ValidationResult({
    required this.isAccepted,
    required this.score,
    required this.threshold,
    required this.label,
    this.errorMessage,
  });

  /// Convenience getter for rejection state.
  bool get isRejected => !isAccepted;

  @override
  String toString() =>
      'ValidationResult(isAccepted: $isAccepted, score: ${score.toStringAsFixed(4)}, threshold: ${threshold.toStringAsFixed(4)}, label: $label)';
}

/// Standalone service for binary Capsicum leaf validation using TensorFlow Lite.
///
/// Runs prior to the six-class disease classifier to gate inference, ensuring
/// non-plant objects, other crop species, or invalid inputs are rejected early.
class CapsicumLeafValidator {
  static const int imageSize = 224;
  static const double defaultThreshold = 0.7797457575798035;

  Interpreter? _interpreter;
  double _threshold = defaultThreshold;
  List<String> _labels = ['non_capsicum_leaf', 'capsicum_leaf'];
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded && _interpreter != null;
  double get threshold => _threshold;
  List<String> get labels => List.unmodifiable(_labels);

  /// Loads the TFLite validator model and its exported configuration.
  Future<void> load() async {
    try {
      // 1. Load exported validation configuration
      final configString = await rootBundle.loadString(
        'assets/capsicum_validator_export/validation_config.json',
      );
      final Map<String, dynamic> config = json.decode(configString);

      if (config.containsKey('accept_threshold')) {
        _threshold = (config['accept_threshold'] as num).toDouble();
      }

      if (config.containsKey('labels')) {
        _labels = List<String>.from(config['labels'] as List);
      }

      // 2. Load labels file if available
      try {
        final labelsString = await rootBundle.loadString(
          'assets/capsicum_validator_export/labels.txt',
        );
        final parsed = labelsString
            .split(RegExp(r'\r?\n'))
            .map((l) => l.trim())
            .where((l) => l.isNotEmpty)
            .toList();
        if (parsed.isNotEmpty) {
          _labels = parsed;
        }
      } catch (e) {
        debugPrint('Validator labels.txt note: $e');
      }

      // 3. Load the binary validator TFLite model
      _interpreter = await Interpreter.fromAsset(
        'assets/capsicum_validator_export/capsicum_leaf_validator.tflite',
      );

      // Verify tensor dimensions match expectations
      final inputShape = _interpreter!.getInputTensor(0).shape;
      final outputShape = _interpreter!.getOutputTensor(0).shape;

      if (inputShape.length != 4 ||
          inputShape[1] != imageSize ||
          inputShape[2] != imageSize ||
          inputShape[3] != 3) {
        throw StateError('Unexpected validator model input shape: $inputShape');
      }

      if (outputShape.length != 2 ||
          outputShape[0] != 1 ||
          outputShape[1] != 1) {
        throw StateError('Unexpected validator model output shape: $outputShape');
      }

      _isLoaded = true;
    } catch (e) {
      _isLoaded = false;
      _interpreter = null;
      debugPrint('Failed to load CapsicumLeafValidator: $e');
      rethrow;
    }
  }

  /// Validates an image that is already pre-resized to [imageSize] x [imageSize].
  ///
  /// This avoids redundant decoding and resizing when the same image is passed
  /// to the subsequent six-class disease classifier.
  ValidationResult validateResized(img.Image resizedImage) {
    if (_interpreter == null) {
      throw StateError('CapsicumLeafValidator model is not loaded.');
    }

    if (resizedImage.width != imageSize || resizedImage.height != imageSize) {
      throw ArgumentError(
        'Image must be resized to ${imageSize}x$imageSize before validation. Got ${resizedImage.width}x${resizedImage.height}',
      );
    }

    // Input format: [1, 224, 224, 3] float32 in range [0, 255].
    // Rescaling(1/127.5, offset=-1) layer is embedded directly inside the model.
    final input = [
      List.generate(
        imageSize,
        (y) => List.generate(imageSize, (x) {
          final pixel = resizedImage.getPixel(x, y);
          return [pixel.r.toDouble(), pixel.g.toDouble(), pixel.b.toDouble()];
        }),
      ),
    ];

    // Output format: [1, 1] float32 sigmoid score
    final output = [List<double>.filled(1, 0.0)];

    _interpreter!.run(input, output);

    final rawScore = output[0][0];
    final score = rawScore.clamp(0.0, 1.0).toDouble();

    // Binary acceptance decision
    final isAccepted = score >= _threshold;
    final label = isAccepted
        ? (_labels.length > 1 ? _labels[1] : 'capsicum_leaf')
        : (_labels.isNotEmpty ? _labels[0] : 'non_capsicum_leaf');

    return ValidationResult(
      isAccepted: isAccepted,
      score: score,
      threshold: _threshold,
      label: label,
    );
  }

  /// Convenience method that decodes raw image bytes and executes binary validation.
  Future<ValidationResult> validateBytes(Uint8List imageBytes) async {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) {
      return ValidationResult(
        isAccepted: false,
        score: 0.0,
        threshold: _threshold,
        label: _labels.isNotEmpty ? _labels[0] : 'non_capsicum_leaf',
        errorMessage: 'Unable to decode image bytes.',
      );
    }

    final resized = img.copyResize(
      decoded,
      width: imageSize,
      height: imageSize,
      interpolation: img.Interpolation.linear,
    );

    return validateResized(resized);
  }

  /// Releases interpreter native resources.
  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isLoaded = false;
  }
}
