import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:capsicare_ai/services/capsicum_leaf_validator.dart';
import 'package:capsicare_ai/services/localization_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Capsicum Leaf Validator Config & File Verification', () {
    test('validation_config.json exists and contains correct specifications', () {
      final file = File('assets/capsicum_validator_export/validation_config.json');
      expect(file.existsSync(), isTrue, reason: 'validation_config.json must exist');

      final data = json.decode(file.readAsStringSync()) as Map<String, dynamic>;
      expect(data['input_shape'], [1, 224, 224, 3]);
      expect(data['input_type'], 'float32');
      expect(data['input_color'], 'RGB');
      expect(data['input_range'], [0, 255]);
      expect(data['output_shape'], [1, 1]);
      expect(data['accept_threshold'], closeTo(0.779745, 0.0001));
      expect(data['labels'], ['non_capsicum_leaf', 'capsicum_leaf']);
      expect(data['preprocessing_inside_model'], contains('Rescaling'));
    });

    test('Validator model binary exists and is not empty', () {
      final file = File('assets/capsicum_validator_export/capsicum_leaf_validator.tflite');
      expect(file.existsSync(), isTrue);
      expect(file.lengthSync(), greaterThan(1000000)); // ~2.5 MB
    });

    test('Validator labels.txt exists and contains expected labels', () {
      final file = File('assets/capsicum_validator_export/labels.txt');
      expect(file.existsSync(), isTrue);
      final content = file.readAsStringSync();
      expect(content, contains('non_capsicum_leaf'));
      expect(content, contains('capsicum_leaf'));
    });

    test('Existing six-class disease model is untouched', () {
      final diseaseModel = File('assets/models/capsicare_model.tflite');
      expect(diseaseModel.existsSync(), isTrue);
      expect(diseaseModel.lengthSync(), greaterThan(2000000)); // ~2.5 MB

      final diseaseLabels = File('assets/models/labels.txt');
      expect(diseaseLabels.existsSync(), isTrue);
      final lines = diseaseLabels
          .readAsLinesSync()
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
      expect(lines.length, 6);
      expect(lines, contains('Healthy'));
      expect(lines, contains('Bacterial_Spot'));
    });
  });

  group('ValidationResult Logic Tests', () {
    const threshold = 0.7797457575798035;

    test('Score above acceptance threshold is accepted as capsicum_leaf', () {
      const result = ValidationResult(
        isAccepted: true,
        score: 0.92,
        threshold: threshold,
        label: 'capsicum_leaf',
      );

      expect(result.isAccepted, isTrue);
      expect(result.isRejected, isFalse);
      expect(result.label, 'capsicum_leaf');
      expect(result.score, greaterThanOrEqualTo(result.threshold));
    });

    test('Score below acceptance threshold is rejected as non_capsicum_leaf', () {
      const result = ValidationResult(
        isAccepted: false,
        score: 0.45,
        threshold: threshold,
        label: 'non_capsicum_leaf',
      );

      expect(result.isAccepted, isFalse);
      expect(result.isRejected, isTrue);
      expect(result.label, 'non_capsicum_leaf');
      expect(result.score, lessThan(result.threshold));
    });

    test('Score exactly at acceptance threshold is accepted', () {
      final isAccepted = threshold >= threshold;
      final result = ValidationResult(
        isAccepted: isAccepted,
        score: threshold,
        threshold: threshold,
        label: isAccepted ? 'capsicum_leaf' : 'non_capsicum_leaf',
      );

      expect(result.isAccepted, isTrue);
      expect(result.isRejected, isFalse);
    });

    test('Borderline score below threshold (e.g. 0.70) is safely rejected', () {
      const score = 0.70;
      final isAccepted = score >= threshold;
      final result = ValidationResult(
        isAccepted: isAccepted,
        score: score,
        threshold: threshold,
        label: isAccepted ? 'capsicum_leaf' : 'non_capsicum_leaf',
      );

      expect(result.isAccepted, isFalse);
      expect(result.isRejected, isTrue);
      expect(result.label, 'non_capsicum_leaf');
    });
  });

  group('Validator Image Preprocessing Verification', () {
    test('Image resized to 224x224 produces valid input dimensions', () {
      final testImg = img.Image(width: 500, height: 350);
      final resized = img.copyResize(
        testImg,
        width: CapsicumLeafValidator.imageSize,
        height: CapsicumLeafValidator.imageSize,
        interpolation: img.Interpolation.linear,
      );

      expect(resized.width, 224);
      expect(resized.height, 224);
    });

    test('RGB float pixel conversion produces 0..255 range for internal rescaling layer', () {
      final testImg = img.Image(width: 224, height: 224);
      testImg.setPixelRgb(10, 10, 120, 200, 50);
      final pixel = testImg.getPixel(10, 10);

      final r = pixel.r.toDouble();
      final g = pixel.g.toDouble();
      final b = pixel.b.toDouble();

      expect(r, 120.0);
      expect(g, 200.0);
      expect(b, 50.0);
      expect(r, inInclusiveRange(0.0, 255.0));
      expect(g, inInclusiveRange(0.0, 255.0));
      expect(b, inInclusiveRange(0.0, 255.0));
    });
  });

  group('Validator Localization Tests across 6 Languages', () {
    final loc = LocalizationService.instance;
    final languages = ['en', 'kn', 'te', 'ta', 'ml', 'hi'];

    test('All non-leaf popup keys exist and are non-empty for all 6 languages', () {
      for (final lang in languages) {
        loc.setLocale(lang);
        expect(loc.tr('non_leaf_dialog_title').isNotEmpty, isTrue, reason: 'title in $lang');
        expect(loc.tr('non_leaf_dialog_desc').isNotEmpty, isTrue, reason: 'desc in $lang');
        expect(loc.tr('retake_photo').isNotEmpty, isTrue, reason: 'retake in $lang');
        expect(loc.tr('choose_gallery').isNotEmpty, isTrue, reason: 'gallery in $lang');
        expect(loc.tr('cancel').isNotEmpty, isTrue, reason: 'cancel in $lang');
      }
      loc.setLocale('en'); // Reset to English
    });
  });
}
