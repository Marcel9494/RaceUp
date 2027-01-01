import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../styles/app_colors.dart';
import '../utils/formatters/distance_formatter.dart';
import '../utils/formatters/run_formatter.dart';

/// Zeigt Distanz, Zeit und Pace eines Laufs nebeneinander.
class RunStatsRow extends StatelessWidget {
  final double distanceInMeters;
  final Duration duration;
  final Duration? pace;
  final double valueFontSize;

  const RunStatsRow({
    super.key,
    required this.distanceInMeters,
    required this.duration,
    required this.pace,
    this.valueFontSize = 16.0,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final distance = formatDistance(
      distanceInMeters / 1000.0,
      t.locale,
      decimalDigits: 2,
    );

    return Row(
      children: [
        _RunValue(
          label: t.translate('run_distance_label'),
          value: t
              .translate('run_distance')
              .replaceAll('{distance}', distance),
          fontSize: valueFontSize,
        ),
        const SizedBox(width: 12.0),
        _RunValue(
          label: t.translate('run_duration_label'),
          value: formatDuration(duration),
          fontSize: valueFontSize,
        ),
        const SizedBox(width: 12.0),
        _RunValue(
          label: t.translate('run_pace_label'),
          value: t
              .translate('run_pace')
              .replaceAll('{pace}', formatPace(pace)),
          fontSize: valueFontSize,
        ),
      ],
    );
  }
}

class _RunValue extends StatelessWidget {
  final String label;
  final String value;
  final double fontSize;

  const _RunValue({
    required this.label,
    required this.value,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12.0, color: AppColors.mutedText),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                // Verhindert, dass die Zeit beim Hochzählen springt.
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
