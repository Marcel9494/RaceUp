import 'package:flutter/material.dart';

import '../../data/helper_models/achievement/achievement.dart';
import '../styles/app_colors.dart';

/// Rundes Abzeichen eines Achievements. Leuchtet, sobald es erreicht ist.
class AchievementBadge extends StatelessWidget {
  final Achievement achievement;
  final bool isUnlocked;
  final double size;

  const AchievementBadge({
    super.key,
    required this.achievement,
    required this.isUnlocked,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isUnlocked
            ? Color.alphaBlend(
                AppColors.accent.withValues(alpha: 0.14),
                AppColors.surface,
              )
            : AppColors.surface,
        border: Border.all(
          color: isUnlocked ? AppColors.accent : AppColors.outline,
          width: 2.0,
        ),
        boxShadow: [
          if (isUnlocked)
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.2),
              blurRadius: 12.0,
            ),
        ],
      ),
      child: Icon(
        achievement.icon,
        size: size / 2.0,
        color: isUnlocked
            ? AppColors.accent
            : AppColors.mutedText.withValues(alpha: 0.5),
      ),
    );
  }
}
