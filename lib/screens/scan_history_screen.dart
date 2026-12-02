import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/disease_info.dart';
import '../models/scan_record.dart';
import '../services/cam_service.dart';
import '../services/localization_service.dart';
import '../services/pdf_report_service.dart';
import '../services/scan_history_database.dart';

class ScanHistoryScreen extends StatefulWidget {
  const ScanHistoryScreen({super.key});

  @override
  State<ScanHistoryScreen> createState() => _ScanHistoryScreenState();
}

class _ScanHistoryScreenState extends State<ScanHistoryScreen> {
  final LocalizationService _loc = LocalizationService.instance;
  final TextEditingController _searchController = TextEditingController();
  final CamService _camService = CamService();

  late Future<List<ScanRecord>> _historyFuture;
  String _selectedFilter = 'All';
  final String _selectedSort = 'newest';

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _camService.load();
    _loc.currentLocale.addListener(_onLocaleChanged);
  }

  void _onLocaleChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _loc.currentLocale.removeListener(_onLocaleChanged);
    _searchController.dispose();
    _camService.dispose();
    super.dispose();
  }

  void _loadHistory() {
    _historyFuture = ScanHistoryDatabase.instance.getScans(
      searchQuery: _searchController.text,
      filterLabel: _selectedFilter,
      sortBy: _selectedSort,
    );
  }

  Future<void> _refresh() async {
    final updatedFuture = ScanHistoryDatabase.instance.getScans(
      searchQuery: _searchController.text,
      filterLabel: _selectedFilter,
      sortBy: _selectedSort,
    );
    setState(() {
      _historyFuture = updatedFuture;
    });
    await updatedFuture;
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${twoDigits(local.day)}/${twoDigits(local.month)}/${local.year} '
        '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
  }

  Future<void> _deleteScan(ScanRecord record) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_loc.tr('confirm_delete')),
        content: Text(_loc.tr('confirm_delete_msg')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_loc.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(_loc.tr('delete')),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await ScanHistoryDatabase.instance.deleteScan(record.id);
    if (mounted) {
      _refresh();
    }
  }

  Future<void> _clearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_loc.tr('confirm_clear_all')),
        content: Text(_loc.tr('confirm_clear_all_msg')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_loc.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(_loc.tr('clear_all')),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await ScanHistoryDatabase.instance.clearHistory();
    if (mounted) {
      _refresh();
    }
  }

  void _showDetails(ScanRecord record) {
    final info = DiseaseInfo.fromLabel(record.label);
    final isHealthy = record.label == 'Healthy';
    final resultColor = isHealthy ? const Color(0xFF237A45) : Colors.deepOrange;

    // Preserved state across StatefulBuilder rebuilds
    bool showHeatmap = false;
    Uint8List? currentHeatmap = record.heatmapBytes;
    bool isGeneratingHeatmap = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          return Container(
            height: MediaQuery.of(bottomSheetContext).size.height * 0.88,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Heatmap toggle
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
                            selected: {showHeatmap},
                            onSelectionChanged: (val) async {
                              final selectHeatmap = val.first;
                              if (selectHeatmap && currentHeatmap == null) {
                                setSheetState(() {
                                  showHeatmap = true;
                                  isGeneratingHeatmap = true;
                                });
                                try {
                                  final generated = await _camService.generateHeatmapOverlay(
                                    originalBytes: record.imageBytes,
                                    predictedLabel: record.label,
                                  );
                                  if (generated != null) {
                                    currentHeatmap = generated;
                                    await ScanHistoryDatabase.instance
                                        .updateScanHeatmap(record.id, generated);
                                  }
                                } catch (e) {
                                  debugPrint('History on-the-fly CAM failed: $e');
                                } finally {
                                  if (sheetContext.mounted) {
                                    setSheetState(() {
                                      isGeneratingHeatmap = false;
                                    });
                                  }
                                }
                              } else {
                                setSheetState(() {
                                  showHeatmap = selectHeatmap;
                                });
                              }
                            },
                            style: SegmentedButton.styleFrom(
                              selectedBackgroundColor:
                                  const Color(0xFF237A45).withValues(alpha: 0.15),
                              selectedForegroundColor: const Color(0xFF194D31),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Image / CAM Heatmap Stack
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Stack(
                            children: [
                              if (showHeatmap && isGeneratingHeatmap)
                                Container(
                                  width: double.infinity,
                                  height: 230,
                                  color: Colors.black12,
                                  child: const Center(
                                    child: CircularProgressIndicator(color: Color(0xFF237A45)),
                                  ),
                                )
                              else
                                Image.memory(
                                  (showHeatmap && currentHeatmap != null)
                                      ? currentHeatmap!
                                      : record.imageBytes,
                                  width: double.infinity,
                                  height: 230,
                                  fit: BoxFit.cover,
                                ),
                              if (showHeatmap && currentHeatmap != null)
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    color: Colors.black.withValues(alpha: 0.65),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.info_outline,
                                          color: Colors.white,
                                          size: 15,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _loc.tr('cam_banner'),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: resultColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                isHealthy
                                    ? _loc.tr('filter_healthy')
                                    : _loc.tr('filter_diseased'),
                                style: TextStyle(
                                  color: resultColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              _formatDate(record.date),
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        Text(
                          info.getLocalizedTitle(),
                          style: const TextStyle(
                            fontSize: 23,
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
                        const SizedBox(height: 8),
                        Text(
                          info.getLocalizedOverview(),
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: Colors.black87,
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Score Container
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F7F4),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _loc.tr('model_score'),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${(record.score * 100).toStringAsFixed(1)}%',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF237A45),
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF237A45).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  record.confidenceTier.toUpperCase(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF237A45),
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        _buildSheetSection(
                          _loc.tr('symptoms_title'),
                          Icons.search,
                          info.getLocalizedSymptoms(),
                          const Color(0xFF237A45),
                        ),
                        const SizedBox(height: 16),

                        _buildSheetSection(
                          _loc.tr('prevention_title'),
                          Icons.shield_outlined,
                          info.getLocalizedPrevention(),
                          const Color(0xFF1565C0),
                        ),
                        const SizedBox(height: 16),

                        _buildSheetSection(
                          _loc.tr('organic_treatment'),
                          Icons.eco_outlined,
                          info.getLocalizedOrganic(),
                          const Color(0xFF2E7D32),
                        ),
                        const SizedBox(height: 16),

                        if (!isHealthy) ...[
                          _buildSheetSection(
                            _loc.tr('chemical_treatment'),
                            Icons.medication_outlined,
                            info.getLocalizedChemical(),
                            const Color(0xFF6A1B9A),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // PDF Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => PdfReportService.previewReport(record),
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
                                onPressed: () => PdfReportService.shareReport(record),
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
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSheetSection(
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
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 15,
                  color: color.withValues(alpha: 0.8),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(fontSize: 12.5, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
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
                          _loc.tr('history_title'),
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF194D31),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _loc.tr('history_subtitle'),
                          style: const TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh',
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Search bar
              TextField(
                controller: _searchController,
                onChanged: (_) => _refresh(),
                decoration: InputDecoration(
                  hintText: _loc.tr('search_history'),
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            _refresh();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Filter chips & Sort row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final filter in [
                      'All',
                      'Healthy',
                      'Diseased',
                      'Bacterial_Spot',
                      'Cercospora_Leaf_Spot',
                      'Powdery_Mildew',
                      'Leaf_Curl',
                      'Nutrition_Deficiency'
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          selected: _selectedFilter == filter,
                          label: Text(
                            filter == 'All'
                                ? _loc.tr('filter_all')
                                : filter == 'Healthy'
                                    ? _loc.tr('filter_healthy')
                                    : filter == 'Diseased'
                                        ? _loc.tr('filter_diseased')
                                        : DiseaseInfo.fromLabel(filter).getLocalizedTitle(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: _selectedFilter == filter
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          onSelected: (selected) {
                            setState(() {
                              _selectedFilter = filter;
                            });
                            _refresh();
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: FutureBuilder<List<ScanRecord>>(
            future: _historyFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF237A45)),
                );
              }

              final records = snapshot.data ?? [];

              if (records.isEmpty) {
                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 80),
                      const Icon(Icons.history, size: 70, color: Color(0xFF9AB7A0)),
                      const SizedBox(height: 14),
                      Center(
                        child: Text(
                          _loc.tr('no_scans_yet'),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: Text(
                          _loc.tr('scan_leaf_first'),
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                    child: Row(
                      children: [
                        Text(
                          '${records.length} ${_loc.tr('history_title')}',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: _clearAll,
                          icon: const Icon(Icons.delete_outline, size: 16),
                          label: Text(_loc.tr('clear_all'), style: const TextStyle(fontSize: 12)),
                          style: TextButton.styleFrom(foregroundColor: Colors.red),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                        itemCount: records.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final record = records[index];
                          final diseaseObj = DiseaseInfo.fromLabel(record.label);

                          return Card(
                            clipBehavior: Clip.antiAlias,
                            color: Colors.white,
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: InkWell(
                              onTap: () => _showDetails(record),
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => _showDetails(record),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.memory(
                                          record.imageBytes,
                                          width: 68,
                                          height: 68,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            diseaseObj.getLocalizedTitle(),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${(record.score * 100).toStringAsFixed(1)}% ${_loc.tr('model_score')}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF237A45),
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            _formatDate(record.date),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Share PDF',
                                      onPressed: () => PdfReportService.shareReport(record),
                                      icon: const Icon(Icons.share, size: 20, color: Color(0xFF237A45)),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete',
                                      onPressed: () => _deleteScan(record),
                                      icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
