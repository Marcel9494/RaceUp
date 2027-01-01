import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/formatters/distance_formatter.dart';
import '../../../../../l10n/app_localizations.dart';

/// Kilometer des ausgewählten Zeitraums über einem Diagramm.
class ChartValue extends StatelessWidget {
  final double distanceInMeters;

  /// Formatierter Tag, Monat oder Jahr.
  final String date;
  final int runCount;

  /// Übersetzungsschlüssel mit den Platzhaltern `{date}` und `{count}`.
  final String descriptionKey;

  const ChartValue({
    super.key,
    required this.distanceInMeters,
    required this.date,
    required this.runCount,
    this.descriptionKey = 'user_profile_chart_runs',
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t
              .translate('run_distance')
              .replaceAll(
                '{distance}',
                formatDistance(
                  distanceInMeters / 1000.0,
                  t.locale,
                  decimalDigits: 1,
                ),
              ),
          style: const TextStyle(fontSize: 24.0, fontWeight: FontWeight.w800),
        ),
        Text(
          t
              .translate(descriptionKey)
              .replaceAll('{date}', date)
              .replaceAll('{count}', '$runCount'),
          style: const TextStyle(fontSize: 13.0, color: AppColors.mutedText),
        ),
      ],
    );
  }
}
