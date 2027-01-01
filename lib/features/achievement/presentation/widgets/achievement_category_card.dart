import 'package:flutter/material.dart';

import '../../../../core/consts/layout_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../core/utils/formatters/distance_formatter.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../../core/widgets/test_data_badge.dart';
import '../../../../data/helper_models/achievement/achievement.dart';
import '../../../../data/helper_models/achievement/achievement_status.dart';
import '../../../../l10n/app_localizations.dart';
import 'achievement_tile.dart';

/// Alle Achievements einer Kategorie mit Überschrift.
class AchievementCategoryCard extends StatelessWidget {
  final AchievementCategory category;

  /// Nur Achievements aus [category].
  final List<AchievementStatus> achievements;

  const AchievementCategoryCard({
    super.key,
    required this.category,
    required this.achievements,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: contentPadding - cardMargin,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context)
                      .translate(category.titleKey)
                      .replaceAll(
                        '{unit}',
                        DistanceFormatter.of(context).unitName,
                      ),
                  style: const TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (achievements.any((status) => status.isTestData))
                const TestDataBadge(),
            ],
          ),
        ),
        const SizedBox(height: 12.0),
        SurfaceCard(
          child: Column(
            children: [
              for (final (index, status) in achievements.indexed) ...[
                if (index > 0)
                  const Divider(height: 1.0, color: AppColors.outline),
                AchievementTile(status: status),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
