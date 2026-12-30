import 'package:flutter/material.dart';

import '../../../../../core/consts/route_consts.dart';
import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/distance_formatter.dart';
import '../../../../../core/utils/league_goal_calculator.dart';
import '../../../../../core/utils/league_scope_name.dart';
import '../../../../../core/widgets/surface_card.dart';
import '../../../../../data/helper_models/league/league_goal.dart';
import '../../../../../data/helper_models/league/league_preview.dart';
import '../../../../../data/helper_models/league/league_scope.dart';
import '../../../../../data/helper_models/league/league_standing.dart';
import '../../../../../l10n/app_localizations.dart';
import 'league_goal_bar.dart';

/// Zeigt den aktuellen Platz in einer Liga und wie viele Kilometer es bis zum
/// Aufstieg oder Klassenerhalt sind. Öffnet beim Antippen die Rangliste der
/// Liga.
class LeagueStandingCard extends StatelessWidget {
  final LeagueScope scope;

  /// Land (ISO 3166-1) der nationalen Liga.
  final String? countryCode;
  final LeagueStanding standing;

  const LeagueStandingCard({
    super.key,
    required this.scope,
    required this.countryCode,
    required this.standing,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final goal = calculateLeagueGoal(standing);

    return SurfaceCard(
      onTap: () => Navigator.of(context).pushNamed(
        leagueRankingRoute,
        arguments: LeaguePreview(
          type: standing.type,
          scope: scope,
          countryCode: countryCode,
          level: standing.level,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                scope == LeagueScope.national
                    ? Icons.flag_rounded
                    : Icons.public_rounded,
                size: 16.0,
                color: AppColors.mutedText,
              ),
              const SizedBox(width: 6.0),
              Expanded(
                child: Text(
                  leagueScopeName(t, scope, countryCode: countryCode),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.0,
                    color: AppColors.mutedText,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18.0,
                color: AppColors.mutedText,
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              t
                  .translate('league_level')
                  .replaceAll('{level}', '${standing.level}'),
              style: const TextStyle(
                fontSize: 24.0,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            t
                .translate('league_rank')
                .replaceAll('{rank}', '${standing.rank}')
                .replaceAll('{count}', '${standing.memberCount}'),
            style: const TextStyle(fontSize: 14.0),
          ),
          const SizedBox(height: 14.0),
          LeagueGoalBar(goal: goal, hasPromotion: standing.level > 1),
          const SizedBox(height: 10.0),
          _LeagueGoalLabel(goal: goal),
        ],
      ),
    );
  }
}

/// Fehlende Kilometer oder Vorsprung als Text.
class _LeagueGoalLabel extends StatelessWidget {
  final LeagueGoal goal;

  const _LeagueGoalLabel({required this.goal});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final distance = goal.distanceInMeters;
    final (icon, color) = switch (goal.type) {
      LeagueGoalType.reachPromotion => (
        Icons.trending_up_rounded,
        AppColors.accent,
      ),
      LeagueGoalType.keepPromotion => (
        Icons.arrow_upward_rounded,
        AppColors.promotion,
      ),
      LeagueGoalType.leaveRelegation => (
        Icons.arrow_downward_rounded,
        AppColors.error,
      ),
      LeagueGoalType.avoidRelegation => (Icons.star_rounded, AppColors.accent),
    };
    final descriptionKey = switch (goal.type) {
      final type when distance != null => type.titleKey,
      LeagueGoalType.keepPromotion => 'league_promotion_zone',
      _ => 'league_top_level',
    };

    final description = Text(
      t.translate(descriptionKey),
      style: const TextStyle(fontSize: 12.0, color: AppColors.mutedText),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18.0, color: color),
            const SizedBox(width: 6.0),
            Expanded(
              child: distance == null
                  ? description
                  : _buildDistance(t, distance),
            ),
          ],
        ),
        if (distance != null) ...[const SizedBox(height: 2.0), description],
      ],
    );
  }

  Widget _buildDistance(AppLocalizations t, double distanceInMeters) {
    final distance = formatDistance(
      distanceInMeters / 1000.0,
      t.locale,
      decimalDigits: 1,
    );

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        t
            .translate(
              goal.type.isLead ? 'league_goal_lead' : 'league_goal_missing',
            )
            .replaceAll('{distance}', distance),
        style: const TextStyle(fontSize: 17.0, fontWeight: FontWeight.w800),
      ),
    );
  }
}
