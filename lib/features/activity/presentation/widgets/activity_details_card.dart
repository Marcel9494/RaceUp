import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/distance_formatter.dart';
import '../../../../core/utils/pace_calculator.dart';
import '../../../../core/utils/season_calculator.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../../data/helper_models/profile/race_distance.dart';
import '../../../../data/models/activity.dart';
import '../../../../l10n/app_localizations.dart';

/// Weitere Werte einer Aktivität als Liste.
class ActivityDetailsCard extends StatelessWidget {
  final Activity activity;

  const ActivityDetailsCard({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final startedAt = activity.startedAt;
    final race = RaceDistance.longestWithin(activity.distanceInMeters);
    final speed = calculateSpeed(activity.duration, activity.distanceInMeters);

    final rows = [
      (
        icon: Icons.play_arrow_rounded,
        label: t.translate('activity_start_time'),
        value: _formatTime(context, startedAt),
      ),
      (
        icon: Icons.flag_rounded,
        label: t.translate('activity_end_time'),
        value: _formatTime(context, startedAt.add(activity.duration)),
      ),
      (
        icon: Icons.speed_rounded,
        label: t.translate('activity_average_speed'),
        value: t
            .translate('activity_speed')
            .replaceAll(
              '{speed}',
              formatDistance(speed, t.locale, decimalDigits: 1),
            ),
      ),
      (
        icon: Icons.emoji_events_rounded,
        label: t.translate('activity_race_distance'),
        value: race == null
            ? t.translate('activity_no_race_distance')
            : t.translate(race.titleKey),
      ),
      (
        icon: Icons.calendar_month_rounded,
        label: t.translate('activity_season'),
        value: formatMonth(seasonStartOf(startedAt), t.locale),
      ),
    ];

    return SurfaceCard(
      child: Column(
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0)
              const Divider(height: 25.0, color: AppColors.outline),
            Row(
              children: [
                Icon(row.icon, size: 20.0, color: AppColors.accent),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    row.label,
                    style: const TextStyle(color: AppColors.mutedText),
                  ),
                ),
                const SizedBox(width: 12.0),
                Flexible(
                  child: Text(
                    row.value,
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _formatTime(BuildContext context, DateTime time) {
    return MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(time),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
  }
}
