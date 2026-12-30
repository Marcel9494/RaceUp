import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/widgets/surface_card.dart';
import '../../../../../data/helper_models/profile/race_distance.dart';
import '../../../../../l10n/app_localizations.dart';
import '../layout/card_header.dart';

/// Zeigt, wie oft ein Benutzer jede Wettkampfdistanz gelaufen ist.
class RaceCountCard extends StatelessWidget {
  final Map<RaceDistance, int> raceCounts;

  const RaceCountCard({super.key, required this.raceCounts});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeader(
            icon: Icons.military_tech_rounded,
            title: t.translate('user_profile_race_counts'),
            isLarge: true,
          ),
          const SizedBox(height: 12.0),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final race in RaceDistance.values)
                Expanded(
                  child: _RaceCount(
                    label: t.translate(race.titleKey),
                    count: raceCounts[race] ?? 0,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RaceCount extends StatelessWidget {
  final String label;
  final int count;

  const _RaceCount({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.0),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 22.0,
              fontWeight: FontWeight.w800,
              color: count == 0 ? AppColors.mutedText : AppColors.text,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.0,
                color: AppColors.mutedText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
