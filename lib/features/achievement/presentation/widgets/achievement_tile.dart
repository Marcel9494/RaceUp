import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/formatters/date_formatter.dart';
import '../../../../core/utils/formatters/distance_formatter.dart';
import '../../../../core/utils/formatters/number_formatter.dart';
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
    final formatter = DistanceFormatter.of(context);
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
                      .replaceAll('{target}', _formatTarget(formatter)),
                  style: const TextStyle(
                    fontSize: 13.0,
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 6.0),
                if (status.isUnlocked)
                  _buildUnlockedLabel(t)
                else if (achievement.target > 1.0)
                  _buildProgress(t, formatter),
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

  Widget _buildProgress(AppLocalizations t, DistanceFormatter formatter) {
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
              .translate('achievement_progress')
              .replaceAll('{current}', _formatCurrentValue(formatter))
              .replaceAll('{target}', _formatTarget(formatter)),
          style: const TextStyle(fontSize: 12.0, color: AppColors.mutedText),
        ),
      ],
    );
  }

  /// Ziel mit Einheit, wenn es eine Strecke ist, z. B. 50 km.
  String _formatTarget(DistanceFormatter formatter) {
    final target = status.achievement.target;
    if (!status.achievement.metric.isDistance) {
      return formatNumber(target, formatter.t.locale);
    }
    final distance = formatter.unit.fromMeters(target);
    return formatter.formatDistance(
      target,
      decimalDigits: distance == distance.roundToDouble() ? 0 : 1,
    );
  }

  String _formatCurrentValue(DistanceFormatter formatter) {
    final locale = formatter.t.locale;
    if (!status.achievement.metric.isDistance) {
      return formatNumber(status.currentValue, locale);
    }
    // Abgerundet, damit es nicht schon vor dem Ziel wie erreicht aussieht.
    final distance = formatter.unit.fromMeters(status.currentValue);
    return formatNumber(
      (distance * 10.0).floor() / 10.0,
      locale,
      decimalDigits: 1,
    );
  }
}
