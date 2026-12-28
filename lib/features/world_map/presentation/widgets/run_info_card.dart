import 'package:flutter/material.dart';

import '../../../../core/consts/route_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/pace_calculator.dart';
import '../../../../core/utils/run_formatter.dart';
import '../../../../core/widgets/run_stats_row.dart';
import '../../../../data/helper_models/user_preview.dart';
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
        padding: const EdgeInsets.fromLTRB(16.0, 8.0, 8.0, 16.0),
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
            _UserTile(user: activity.user),
            const SizedBox(height: 8.0),
            RunStatsRow(
              distanceInMeters: activity.distanceInMeters,
              duration: activity.duration,
              pace: calculatePace(activity.duration, activity.distanceInMeters),
            ),
          ],
        ),
      ),
    );
  }
}

/// Benutzer, der den Lauf gelaufen ist. Öffnet beim Antippen sein Profil.
class _UserTile extends StatelessWidget {
  final UserPreview user;

  const _UserTile({required this.user});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      horizontalTitleGap: 12.0,
      leading: CircleAvatar(
        radius: 16.0,
        backgroundColor: AppColors.accent.withValues(alpha: 0.14),
        foregroundColor: AppColors.accent,
        child: const Icon(Icons.person_rounded, size: 20.0),
      ),
      title: Text(
        user.name.isEmpty
            ? AppLocalizations.of(context).translate('user_guest_name')
            : user.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.mutedText,
      ),
      onTap: () => Navigator.of(
        context,
      ).pushNamed(userProfileRoute, arguments: user),
    );
  }
}
