import 'package:flutter/material.dart';

import '../../../../../core/consts/layout_consts.dart';
import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/widgets/achievement_badge.dart';
import '../../../../../data/helper_models/achievement/achievement_status.dart';
import '../../../../../l10n/app_localizations.dart';

/// Zeigt die erreichten Achievements eines Benutzers nebeneinander. Lässt sich
/// seitlich scrollen, wenn sie nicht alle auf den Bildschirm passen.
class AchievementRow extends StatelessWidget {
  static const double _itemWidth = 82.0;
  static const double _badgeSize = 40.0;

  /// Nur erreichte Achievements.
  final List<AchievementStatus> achievements;
  final VoidCallback onPressed;

  const AchievementRow({
    super.key,
    required this.achievements,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    if (achievements.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: contentPadding - cardSpacing,
        ),
        child: Text(
          t.translate('user_profile_no_achievements'),
          style: const TextStyle(color: AppColors.mutedText),
        ),
      );
    }
    return Material(
      type: MaterialType.transparency,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        // Dadurch reicht die Reihe bis zum Rand des Bildschirms.
        clipBehavior: Clip.none,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final status in achievements) _buildItem(t, status),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(AppLocalizations t, AchievementStatus status) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12.0),
      child: SizedBox(
        width: _itemWidth,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3.0, vertical: 4.0),
          child: Column(
            children: [
              AchievementBadge(
                achievement: status.achievement,
                isUnlocked: true,
                size: _badgeSize,
              ),
              const SizedBox(height: 6.0),
              Text(
                t.translate(status.achievement.titleKey),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
