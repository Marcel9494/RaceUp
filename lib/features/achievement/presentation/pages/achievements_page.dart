import 'package:flutter/material.dart';

import '../../../../core/consts/layout_consts.dart';
import '../../../../data/helper_models/achievement/achievement.dart';
import '../../../../data/helper_models/achievement/achievement_status.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/achievement_category_card.dart';
import '../widgets/achievement_summary_card.dart';

/// Zeigt alle Achievements und wie weit ein Benutzer jeweils ist.
class AchievementsPage extends StatelessWidget {
  /// Alle Achievements, auch die noch nicht erreichten.
  final List<AchievementStatus> achievements;

  const AchievementsPage({super.key, required this.achievements});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    const categories = AchievementCategory.values;

    return Scaffold(
      appBar: AppBar(title: Text(t.translate('achievement_title'))),
      body: ListView.separated(
        padding: EdgeInsets.fromLTRB(
          cardSpacing,
          16.0,
          cardSpacing,
          32.0 + MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) => const SizedBox(height: 28.0),
        itemBuilder: (context, index) => index == 0
            ? AchievementSummaryCard(
                unlockedCount: achievements
                    .where((status) => status.isUnlocked)
                    .length,
                totalCount: achievements.length,
              )
            : _buildCategory(categories[index - 1]),
      ),
    );
  }

  Widget _buildCategory(AchievementCategory category) {
    return AchievementCategoryCard(
      category: category,
      achievements: [
        for (final status in achievements)
          if (status.achievement.category == category) status,
      ],
    );
  }
}
