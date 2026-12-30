import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../../l10n/app_localizations.dart';

/// Zeigt, wie viele Achievements der Benutzer schon erreicht hat.
class AchievementSummaryCard extends StatelessWidget {
  final int unlockedCount;
  final int totalCount;

  const AchievementSummaryCard({
    super.key,
    required this.unlockedCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Row(
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            size: 40.0,
            color: AppColors.accent,
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)
                      .translate('achievement_summary')
                      .replaceAll('{count}', '$unlockedCount')
                      .replaceAll('{total}', '$totalCount'),
                  style: const TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10.0),
                LinearProgressIndicator(
                  value: unlockedCount / totalCount,
                  minHeight: 8.0,
                  borderRadius: BorderRadius.circular(4.0),
                  color: AppColors.accent,
                  backgroundColor: AppColors.outline,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
