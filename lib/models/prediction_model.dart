import 'dart:typed_data';

enum ConfidenceTier {
  high,
  moderate,
  low,
  unsupported,
}

class LeafPrediction {
  final String label;
  final double score;
  final List<double> scores;
  final Map<String, double> classProbabilities;
  final Uint8List? heatmapBytes;
  final bool isLikelyNonLeaf;

  const LeafPrediction({
    required this.label,
    required this.score,
    required this.scores,
    required this.classProbabilities,
    this.heatmapBytes,
    this.isLikelyNonLeaf = false,
  });

  ConfidenceTier get confidenceTier {
    if (isLikelyNonLeaf) return ConfidenceTier.unsupported;
    if (score >= 0.75) return ConfidenceTier.high;
    if (score >= 0.50) return ConfidenceTier.moderate;
    return ConfidenceTier.low;
  }

  bool get isHighConfidence => confidenceTier == ConfidenceTier.high;
  bool get isModerateConfidence => confidenceTier == ConfidenceTier.moderate;
  bool get isLowConfidence => confidenceTier == ConfidenceTier.low;
}
