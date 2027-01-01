import 'package:flutter/material.dart';

import '../../../../../core/consts/google_maps_consts.dart';
import '../../../../../core/consts/route_consts.dart';
import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/activity/pace_calculator.dart';
import '../../../../../core/utils/formatters/clock_time_formatter.dart';
import '../../../../../core/utils/formatters/run_formatter.dart';
import '../../../../../core/widgets/run_stats_row.dart';
import '../../../../../core/widgets/surface_card.dart';
import '../../../../../data/helper_models/activity_link.dart';
import '../../../../../data/helper_models/profile/activity_summary.dart';
import '../../../../../l10n/app_localizations.dart';
import 'run_map_preview.dart';

/// Lauf mit seiner Strecke in der Liste der Profilseite. Öffnet beim Antippen
/// seine Seite.
class ProfileRunCard extends StatelessWidget {
  final ActivitySummary run;

  const ProfileRunCard({super.key, required this.run});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final startedAt = run.startedAt.toLocal();

    return SurfaceCard(
      onTap: () => Navigator.of(
        context,
      ).pushNamed(activityRoute, arguments: ActivityLink(id: run.id)),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18.0,
                backgroundColor: AppColors.accent.withValues(alpha: 0.14),
                foregroundColor: AppColors.accent,
                child: const Icon(Icons.directions_run_rounded, size: 20.0),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.translate(runTitleKey(startedAt)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      t
                          .translate('user_profile_run_start')
                          .replaceAll(
                            '{date}',
                            MaterialLocalizations.of(
                              context,
                            ).formatShortDate(startedAt),
                          )
                          .replaceAll(
                            '{time}',
                            formatClockTime(context, startedAt),
                          ),
                      style: const TextStyle(
                        fontSize: 13.0,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.mutedText,
              ),
            ],
          ),
          if (isGoogleMapsConfigured) ...[
            const SizedBox(height: 14.0),
            RunMapPreview(activityId: run.id),
          ],
          const SizedBox(height: 14.0),
          RunStatsRow(
            distanceInMeters: run.distanceInMeters,
            duration: run.duration,
            pace: calculatePace(run.duration, run.distanceInMeters),
          ),
        ],
      ),
    );
  }
}
