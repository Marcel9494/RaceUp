import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/formatters/date_formatter.dart';
import '../../../../core/utils/formatters/run_formatter.dart';
import '../../../../l10n/app_localizations.dart';

/// Kopf der Seite einer Aktivität mit Titel und Datum.
class ActivityHeader extends StatelessWidget {
  final DateTime startedAt;

  const ActivityHeader({super.key, required this.startedAt});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Row(
      children: [
        CircleAvatar(
          radius: 24.0,
          backgroundColor: AppColors.accent.withValues(alpha: 0.14),
          foregroundColor: AppColors.accent,
          child: const Icon(Icons.directions_run_rounded, size: 26.0),
        ),
        const SizedBox(width: 14.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.translate(runTitleKey(startedAt)),
                style: const TextStyle(
                  fontSize: 22.0,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2.0),
              Text(
                formatDayWithWeekday(startedAt, t.locale),
                style: const TextStyle(
                  fontSize: 14.0,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
