import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';

/// Darstellung des Verlaufs.
enum ChartView {
  chart(Icons.bar_chart_rounded, 'user_profile_view_chart'),
  grid(Icons.grid_view_rounded, 'user_profile_view_grid');

  final IconData icon;

  /// Übersetzungsschlüssel der Bezeichnung.
  final String titleKey;

  const ChartView(this.icon, this.titleKey);
}

/// Wechselt zwischen Diagramm und Raster.
class ChartViewSwitch extends StatelessWidget {
  static const double _borderRadius = 12.0;

  final ChartView selected;
  final ValueChanged<ChartView> onChanged;

  const ChartViewSwitch({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return SegmentedButton<ChartView>(
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.mutedText,
        selectedBackgroundColor: AppColors.accent.withValues(alpha: 0.14),
        selectedForegroundColor: AppColors.accent,
        side: const BorderSide(color: AppColors.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_borderRadius),
        ),
        visualDensity: VisualDensity.compact,
      ),
      segments: [
        for (final view in ChartView.values)
          ButtonSegment(
            value: view,
            icon: Icon(view.icon, size: 20.0),
            tooltip: t.translate(view.titleKey),
          ),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}
