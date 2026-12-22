import '../../shared/widgets/growth_tree.dart';

/// Non-punitive warmth points needed for each tree stage.
///
/// Points only ever grow: edits and repeated imports reuse the same entity id
/// and never add points, and there is no penalty or reset for missed days.
const List<int> warmthStageThresholds = [0, 4, 10, 18, 30];

GrowthStage stageForWarmthPoints(int points) {
  final safe = points < 0 ? 0 : points;
  var stage = 0;
  for (var i = 0; i < warmthStageThresholds.length; i++) {
    if (safe >= warmthStageThresholds[i]) stage = i;
  }
  return GrowthStage.values[stage];
}

int? nextWarmthThreshold(int points) {
  final safe = points < 0 ? 0 : points;
  for (final threshold in warmthStageThresholds) {
    if (safe < threshold) return threshold;
  }
  return null;
}
