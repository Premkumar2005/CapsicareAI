import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../data/disease_info.dart';
import '../models/prediction_model.dart';
import '../models/scan_record.dart';
import '../services/capsicum_leaf_validator.dart';
import '../services/leaf_classifier.dart';
import '../services/localization_service.dart';
import '../services/pdf_report_service.dart';
import '../services/scan_history_database.dart';

class LeafScanScreen extends StatefulWidget {
  const LeafScanScreen({super.key});

  @override
  State<LeafScanScreen> createState() => _LeafScanScreenState();
}

class _LeafScanScreenState extends State<LeafScanScreen> {
  final ImagePicker _picker = ImagePicker();
  final LeafClassifier _classifier = LeafClassifier();
  final CapsicumLeafValidator _validator = CapsicumLeafValidator();
  final LocalizationService _loc = LocalizationService.instance;

  late final Future<void> _modelsReady;

  Uint8List? _imageBytes;
  LeafPrediction? _prediction;

  bool _isBusy = false;
  bool _showHeatmap = false;
  bool _showProbabilities = false;
  String? _error;
  ScanRecord? _savedRecord;

  @override
  void initState() {
    super.initState();
    // Load both validator and six-class disease classifier models in parallel
    _modelsReady = Future.wait([
      _classifier.load(),
      _validator.load(),
    ]);
    _loc.currentLocale.addListener(_onLocaleChanged);
  }

  void _onLocaleChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _loc.currentLocale.removeListener(_onLocaleChanged);
    _classifier.dispose();
    _validator.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedImage = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedImage == null) return;

      final bytes = await pickedImage.readAsBytes();

      if (!mounted) return;

      setState(() {
        _imageBytes = bytes;
        _prediction = null;
        _savedRecord = null;
        _error = null;
        _isBusy = true;
        _showHeatmap = false;
      });

      // Wait until both the validator and disease classification models are ready.
      await _modelsReady;

      // 1. Single image decode, bake EXIF orientation, and center-crop to 1:1 aspect
      final decodedImage = img.decodeImage(bytes);
      if (decodedImage == null) {
        throw const FormatException('Unable to read this image.');
      }

      final orientedImage = img.bakeOrientation(decodedImage);

      // Center-crop to square to preserve leaf geometry without stretching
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

      final resizedImage = img.copyResize(
        squareImage,
        width: CapsicumLeafValidator.imageSize,
        height: CapsicumLeafValidator.imageSize,
        interpolation: img.Interpolation.linear,
      );

      // 2. Stage 1: Run Capsicum Leaf Validator first
      final validationResult = _validator.validateResized(resizedImage);

      if (!mounted) return;

      // If rejected by the validator:
      // Clear scan field, do not save to SQLite, do not run disease model, and show non-leaf popup.
      if (validationResult.isRejected) {
        setState(() {
          _imageBytes = null;
          _prediction = null;
          _savedRecord = null;
          _isBusy = false;
        });

        _showNonCapsicumLeafDialog();
        return;
      }

      // 3. Stage 2: Valid Capsicum leaf - run the existing six-class disease classifier
      final result = await _classifier.predict(
        bytes,
        preResizedImage: resizedImage,
      );

      if (!mounted) return;

      setState(() {
        _prediction = result;
      });

      // 4. Save the scan with original image AND explainable CAM heatmap into SQLite only for valid leaves.
      try {
        final id = await ScanHistoryDatabase.instance.saveScan(
          label: result.label,
          score: result.score,
          imageBytes: bytes,
          heatmapBytes: result.heatmapBytes,
          confidenceTier: result.confidenceTier.name,
        );

        final record = ScanRecord(
          id: id,
          label: result.label,
          score: result.score,
          scannedAt: DateTime.now().millisecondsSinceEpoch,
          imageBytes: bytes,
          heatmapBytes: result.heatmapBytes,
          confidenceTier: result.confidenceTier.name,
        );

        if (mounted) {
          setState(() {
            _savedRecord = record;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: const Color(0xFF237A45),
              content: Text(_loc.tr('save_success')),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        debugPrint('CapsiCare: History save failed: $e');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not analyse image: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  void _showNonCapsicumLeafDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        actionsPadding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.amber.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.warning_amber_rounded, color: Colors.amber.shade900, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _loc.tr('non_leaf_dialog_title'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF194D31),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _loc.tr('non_leaf_dialog_desc'),
              style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F8F4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF237A45).withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tips_and_updates_outlined, size: 18, color: Color(0xFF237A45)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _loc.tr('confidence_hint'),
                      style: const TextStyle(fontSize: 11, color: Color(0xFF194D31)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _pickImage(ImageSource.gallery);
                  },
                  icon: const Icon(Icons.photo_library_outlined, size: 16),
                  label: Text(_loc.tr('choose_gallery'), style: const TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF237A45),
                    side: const BorderSide(color: Color(0xFF237A45)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _pickImage(ImageSource.camera);
                  },
                  icon: const Icon(Icons.camera_alt_outlined, size: 16),
                  label: Text(_loc.tr('retake_photo'), style: const TextStyle(fontSize: 12)),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF237A45),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                _loc.tr('cancel'),
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _loc.tr('scanner_title'),
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF194D31),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _loc.tr('scanner_subtitle'),
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: _loc.tr('language_setting'),
                onPressed: () async {
                  final langs = LocalizationService.supportedLanguages.keys.toList();
                  final nextIndex = (langs.indexOf(_loc.currentLocale.value) + 1) % langs.length;
                  final nextLang = langs[nextIndex];
                  _loc.setLocale(nextLang);
                  try {
                    final curr = await ScanHistoryDatabase.instance.getProfile();
                    await ScanHistoryDatabase.instance.saveProfile(
                      FarmerProfile(
                        farmerName: curr.farmerName,
                        farmName: curr.farmName,
                        location: curr.location,
                        acreage: curr.acreage,
                        cropAgeWeeks: curr.cropAgeWeeks,
                        preferredLanguage: nextLang,
                      ),
                    );
                  } catch (_) {}
                },
                icon: Text(
                  _loc.currentLocale.value.toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Color(0xFF194D31),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Heatmap toggle (available once prediction with CAM is ready)
          if (_prediction?.heatmapBytes != null) ...[
            Center(
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.image_outlined),
                    label: Text(_loc.tr('tab_original')),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.grain_outlined),
                    label: Text(_loc.tr('tab_heatmap')),
                  ),
                ],
                selected: {_showHeatmap},
                onSelectionChanged: (newSelection) {
                  setState(() {
                    _showHeatmap = newSelection.first;
                  });
                },
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor:
                      const Color(0xFF237A45).withValues(alpha: 0.15),
                  selectedForegroundColor: const Color(0xFF194D31),
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Scanning tip guidance banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF81C784).withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.center_focus_strong,
                  color: Color(0xFF2E7D32),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _loc.tr('scan_guide_tip'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF1B5E20),
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Image preview area
          Container(
            width: double.infinity,
            height: 260,
            decoration: BoxDecoration(
              color: const Color(0xFFE5F1E6),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFD1E5D3)),
            ),
            child: _imageBytes == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.add_a_photo_outlined,
                        size: 55,
                        color: Color(0xFF237A45),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _loc.tr('no_leaf_selected'),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF194D31),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _loc.tr('select_photo_prompt'),
                        style: const TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(21),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.memory(
                          (_showHeatmap && _prediction?.heatmapBytes != null)
                              ? _prediction!.heatmapBytes!
                              : _imageBytes!,
                          width: double.infinity,
                          height: 260,
                          fit: BoxFit.cover,
                        ),
                        if (_showHeatmap && _prediction?.heatmapBytes != null)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              color: Colors.black.withValues(alpha: 0.65),
                              child: Text(
                                '🔥 ${_loc.tr('cam_banner')}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),

          const SizedBox(height: 18),

          // Camera and gallery buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isBusy ? null : () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: Text(_loc.tr('btn_camera')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF237A45),
                    side: const BorderSide(color: Color(0xFF237A45)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isBusy ? null : () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(_loc.tr('btn_gallery')),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF237A45),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Loading indicator
          if (_isBusy)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    CircularProgressIndicator(color: Color(0xFF237A45)),
                    SizedBox(height: 14),
                    Text(
                      'Analysing leaf & generating Explainable AI heatmap...',
                      style: TextStyle(color: Color(0xFF194D31), fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ),

          // Error message
          if (_error != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Text(_error!, style: TextStyle(color: Colors.red.shade800)),
            ),

          // Prediction result (shown only for confirmed leaf scans)
          if (_prediction != null && !_prediction!.isLikelyNonLeaf && !_isBusy)
            _buildResultCard(_prediction!),
        ],
      ),
    );
  }

  Widget _buildConfidenceBadge(LeafPrediction pred) {
    Color badgeColor;
    Color textColor;
    IconData icon;
    String label;

    switch (pred.confidenceTier) {
      case ConfidenceTier.high:
        badgeColor = const Color(0xFFE1F0E3);
        textColor = const Color(0xFF194D31);
        icon = Icons.verified_outlined;
        label = _loc.tr('confidence_high');
        break;
      case ConfidenceTier.moderate:
        badgeColor = const Color(0xFFFFF3CD);
        textColor = const Color(0xFF856404);
        icon = Icons.info_outline;
        label = _loc.tr('confidence_moderate');
        break;
      case ConfidenceTier.low:
        badgeColor = const Color(0xFFF8D7DA);
        textColor = const Color(0xFF721C24);
        icon = Icons.warning_amber_rounded;
        label = _loc.tr('confidence_low');
        break;
      case ConfidenceTier.unsupported:
        badgeColor = const Color(0xFFFFE5D0);
        textColor = const Color(0xFFD35400);
        icon = Icons.hide_image_outlined;
        label = _loc.tr('confidence_unsupported');
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(LeafPrediction prediction) {
    final info = DiseaseInfo.fromLabel(prediction.label);
    final isHealthy = prediction.label == 'Healthy';
    final scoreStr = '${(prediction.score * 100).toStringAsFixed(1)}%';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.analytics_outlined,
                color: Color(0xFF237A45),
                size: 26,
              ),
              const SizedBox(width: 10),
              Text(
                _loc.tr('diagnosis_heading'),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              if (_savedRecord != null)
                IconButton(
                  tooltip: _loc.tr('share_pdf'),
                  onPressed: () => PdfReportService.shareReport(_savedRecord!),
                  icon: const Icon(Icons.share, color: Color(0xFF237A45)),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Confidence & Reliability Alert
          _buildConfidenceBadge(prediction),

          if (prediction.isLikelyNonLeaf) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3CD),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFEEBA)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning, color: Colors.amber, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _loc.tr('confidence_hint'),
                      style: const TextStyle(fontSize: 12, color: Color(0xFF856404)),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Disease Title
          Text(
            info.getLocalizedTitle(),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF194D31),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            info.scientificName,
            style: const TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            info.getLocalizedOverview(),
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 18),

          // Score bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _loc.tr('model_score'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                scoreStr,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF237A45),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: prediction.score,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              color: const Color(0xFF237A45),
            ),
          ),

          const SizedBox(height: 14),

          // Collapsible class probability breakdown
          InkWell(
            onTap: () {
              setState(() {
                _showProbabilities = !_showProbabilities;
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(
                    _showProbabilities
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 20,
                    color: const Color(0xFF237A45),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _loc.tr('confidence_breakdown'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF237A45),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_showProbabilities) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF7FAF7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: prediction.classProbabilities.entries.map((entry) {
                  final percent = (entry.value * 100).toStringAsFixed(1);
                  final isTop = entry.key == prediction.label;
                  final diseaseObj = DiseaseInfo.fromLabel(entry.key);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            diseaseObj.getLocalizedTitle(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isTop ? FontWeight.bold : FontWeight.normal,
                              color: isTop ? const Color(0xFF194D31) : Colors.black87,
                            ),
                          ),
                        ),
                        Text(
                          '$percent%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isTop ? FontWeight.bold : FontWeight.normal,
                            color: isTop ? const Color(0xFF237A45) : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const Divider(height: 32),

          // Symptoms
          _buildInfoSection(
            _loc.tr('symptoms_title'),
            Icons.search,
            info.getLocalizedSymptoms(),
            const Color(0xFF237A45),
          ),

          const SizedBox(height: 18),

          // Favorable conditions banner
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F7F4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.wb_sunny_outlined, size: 18, color: Color(0xFF237A45)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _loc.tr('favorable_conditions'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF194D31),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        info.getLocalizedConditions(),
                        style: const TextStyle(fontSize: 12, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // Cultural Prevention
          _buildInfoSection(
            _loc.tr('prevention_title'),
            Icons.shield_outlined,
            info.getLocalizedPrevention(),
            const Color(0xFF1565C0),
          ),

          const SizedBox(height: 18),

          // Organic & Biological Treatment
          _buildInfoSection(
            _loc.tr('organic_treatment'),
            Icons.eco_outlined,
            info.getLocalizedOrganic(),
            const Color(0xFF2E7D32),
          ),

          const SizedBox(height: 18),

          // Chemical Treatment
          if (!isHealthy) ...[
            _buildInfoSection(
              _loc.tr('chemical_treatment'),
              Icons.medication_outlined,
              info.getLocalizedChemical(),
              const Color(0xFF6A1B9A),
            ),
            const SizedBox(height: 18),
          ],

          // Caution
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF5E5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFFE0B2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: Colors.orange, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    info.getLocalizedCaution(),
                    style: const TextStyle(fontSize: 12, height: 1.5),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // PDF Actions
          if (_savedRecord != null)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => PdfReportService.previewReport(_savedRecord!),
                    icon: const Icon(Icons.picture_as_pdf),
                    label: Text(_loc.tr('preview_pdf')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF237A45),
                      side: const BorderSide(color: Color(0xFF237A45)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => PdfReportService.shareReport(_savedRecord!),
                    icon: const Icon(Icons.share),
                    label: Text(_loc.tr('share_pdf')),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF237A45),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(
    String title,
    IconData icon,
    List<String> items,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 16,
                  color: color.withValues(alpha: 0.8),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
