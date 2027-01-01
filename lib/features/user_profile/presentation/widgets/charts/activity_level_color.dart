import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/statistics/activity_level.dart';

/// Deckkraft der Signalfarbe für die Stufen ab 1.
const List<double> _levelOpacities = [0.3, 0.5, 0.75, 1.0];

/// Farbe für Tage, die noch in der Zukunft liegen.
final Color futureDayColor = Color.alphaBlend(
  AppColors.outline.withValues(alpha: 0.35),
  AppColors.surface,
);

/// Farbe eines Tages je nach Stufe aus [calculateActivityLevel]. Je heller,
/// desto weiter ist der Benutzer gelaufen.
Color activityLevelColor(int level) {
  if (level == 0) {
    return AppColors.outline;
  }
  return Color.alphaBlend(
    AppColors.accent.withValues(alpha: _levelOpacities[level - 1]),
    AppColors.surface,
  );
}
