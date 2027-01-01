import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/formatters/date_formatter.dart';
import '../../../../core/utils/formatters/distance_formatter.dart';
import '../../../../core/widgets/achievement_badge.dart';
import '../../../../data/helper_models/achievement/achievement_status.dart';
import '../../../../l10n/app_localizations.dart';

/// Achievement mit Beschreibung. Zeigt, wann es erreicht wurde oder wie viel
/// noch fehlt.
class AchievementTile extends StatelessWidget {
  final AchievementStatus status;

  const AchievementTile({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final achievement = status.achievement;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          AchievementBadge(
            achievement: achievement,
            isUnlocked: status.isUnlocked,
            size: 52.0,
          ),
          const SizedBox(width: 14.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.translate(achievement.titleKey),
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w700,
                    color: status.isUnlocked
                        ? AppColors.text
                        : AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 2.0),
                Text(
                  t
                      .translate(achievement.descriptionKey)
                      .replaceAll('{target}', _formatTarget(t)),
                  style: const TextStyle(
                    fontSize: 13.0,
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 6.0),
                if (status.isUnlocked)
                  _buildUnlockedLabel(t)
                else if (achievement.target > 1.0)
                  _buildProgress(t),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnlockedLabel(AppLocalizations t) {
    final unlockedAt = status.unlockedAt;

    return Row(
      children: [
        const Icon(
          Icons.check_circle_rounded,
          size: 16.0,
          color: AppColors.accent,
        ),
        const SizedBox(width: 6.0),
        Expanded(
          child: Text(
            unlockedAt == null
                ? t.translate('achievement_unlocked')
                : t
                      .translate('achievement_unlocked_at')
                      .replaceAll(
                        '{date}',
                        formatDay(unlockedAt.toLocal(), t.locale),
                      ),
            style: const TextStyle(fontSize: 13.0, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildProgress(AppLocalizations t) {
    return Row(
      children: [
        Expanded(
          child: LinearProgressIndicator(
            value: status.progress,
            minHeight: 6.0,
            borderRadius: BorderRadius.circular(3.0),
            color: AppColors.accent,
            backgroundColor: AppColors.outline,
          ),
        ),
        const SizedBox(width: 12.0),
        Text(
          t
              .translate(
                status.achievement.metric.isDistance
                    ? 'achievement_distance_progress'
                    : 'achievement_count_progress',
              )
              .replaceAll('{current}', _formatCurrentValue(t))
              .replaceAll('{target}', _formatTarget(t)),
          style: const TextStyle(fontSize: 12.0, color: AppColors.mutedText),
        ),
      ],
    );
  }

  String _formatTarget(AppLocalizations t) {
    final target = status.achievement.target;
    if (!status.achievement.metric.isDistance) {
      return formatDistance(target, t.locale);
    }
    final kilometers = target / 1000.0;
    return formatDistance(
      kilometers,
      t.locale,
      decimalDigits: kilometers == kilometers.roundToDouble() ? 0 : 1,
    );
  }

  String _formatCurrentValue(AppLocalizations t) {
    if (!status.achievement.metric.isDistance) {
      return formatDistance(status.currentValue, t.locale);
    }
    // Abgerundet, damit es nicht schon vor dem Ziel wie erreicht aussieht.
    return formatDistance(
      (status.currentValue / 100.0).floor() / 10.0,
      t.locale,
      decimalDigits: 1,
    );
  }
}
