import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/statistics/achievement_calculator.dart';
import '../../../../../core/widgets/test_data_badge.dart';
import '../../../../../data/helper_models/achievement/achievement_status.dart';
import '../../../../../l10n/app_localizations.dart';
import '../cards/achievement_row.dart';
import 'card_header.dart';

/// Erreichte Achievements in der Übersicht des Profils. Öffnet beim Antippen
/// alle Achievements.
class AchievementSection extends StatelessWidget {
  /// Alle Achievements, auch die noch nicht erreichten.
  final List<AchievementStatus> achievements;
  final VoidCallback onPressed;

  const AchievementSection({
    super.key,
    required this.achievements,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final unlockedAchievements = findUnlockedAchievements(achievements);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6.0),
            child: Row(
              children: [
                Expanded(
                  child: CardHeader(
                    icon: Icons.emoji_events_rounded,
                    title: t
                        .translate('user_profile_achievements')
                        .replaceAll('{count}', '${unlockedAchievements.length}')
                        .replaceAll('{total}', '${achievements.length}'),
                    isLarge: true,
                  ),
                ),
                if (unlockedAchievements.any((status) => status.isTestData))
                  const TestDataBadge(),
                const SizedBox(width: 4.0),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.mutedText,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8.0),
        AchievementRow(
          achievements: unlockedAchievements,
          onPressed: onPressed,
        ),
      ],
    );
  }
}
