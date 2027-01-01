import 'package:flutter/material.dart';

import '../../../../core/consts/route_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/activity/pace_calculator.dart';
import '../../../../core/utils/formatters/run_formatter.dart';
import '../../../../core/widgets/run_stats_row.dart';
import '../../../../core/widgets/user_tile.dart';
import '../../../../data/helper_models/activity_link.dart';
import '../../../../data/models/activity.dart';
import '../../../../l10n/app_localizations.dart';

/// Zeigt die wichtigsten Informationen zu einem Lauf auf der Karte.
class RunInfoCard extends StatelessWidget {
  final Activity activity;
  final VoidCallback onClosePressed;

  const RunInfoCard({
    super.key,
    required this.activity,
    required this.onClosePressed,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Material(
      color: AppColors.surface,
      elevation: 8.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: const BorderSide(color: AppColors.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 8.0, 8.0, 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.directions_run_rounded,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.translate(runTitleKey(activity.startedAt)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(activity.startedAt),
                        style: const TextStyle(
                          fontSize: 13.0,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onClosePressed,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  color: AppColors.mutedText,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 4.0),
            UserTile(user: activity.user),
            const SizedBox(height: 8.0),
            RunStatsRow(
              distanceInMeters: activity.distanceInMeters,
              duration: activity.duration,
              pace: calculatePace(activity.duration, activity.distanceInMeters),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pushNamed(
                  activityRoute,
                  arguments: ActivityLink.loaded(activity),
                ),
                child: Text(t.translate('world_map_run_more')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
