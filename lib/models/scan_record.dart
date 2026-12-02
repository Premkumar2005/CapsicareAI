import 'dart:typed_data';

class ScanRecord {
  final int id;
  final String label;
  final double score;
  final int scannedAt;
  final Uint8List imageBytes;
  final Uint8List? heatmapBytes;
  final String confidenceTier;

  const ScanRecord({
    required this.id,
    required this.label,
    required this.score,
    required this.scannedAt,
    required this.imageBytes,
    this.heatmapBytes,
    this.confidenceTier = 'high',
  });

  DateTime get date => DateTime.fromMillisecondsSinceEpoch(scannedAt);

  factory ScanRecord.fromMap(Map<String, Object?> map) {
    return ScanRecord(
      id: map['id'] as int,
      label: map['label'] as String,
      score: (map['score'] as num).toDouble(),
      scannedAt: map['scanned_at'] as int,
      imageBytes: map['image'] as Uint8List,
      heatmapBytes: map['heatmap'] as Uint8List?,
      confidenceTier: (map['confidence_tier'] as String?) ?? 'high',
    );
  }
}
