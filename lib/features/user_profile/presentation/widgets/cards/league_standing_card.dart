import 'package:flutter/material.dart';

import '../../../../../core/consts/route_consts.dart';
import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/league_scope_name.dart';
import '../../../../../core/utils/league_zone.dart';
import '../../../../../core/widgets/surface_card.dart';
import '../../../../../data/helper_models/league/league_preview.dart';
import '../../../../../data/helper_models/league/league_scope.dart';
import '../../../../../data/helper_models/league/league_standing.dart';
import '../../../../../l10n/app_localizations.dart';

/// Zeigt den aktuellen Platz in einer Liga und wie weit es bis zum Auf- oder
/// Abstieg ist. Öffnet beim Antippen die Rangliste der Liga.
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
          _LeagueRankBar(standing: standing),
          const SizedBox(height: 10.0),
          _LeagueZoneLabel(standing: standing),
        ],
      ),
    );
  }
}

/// Lage des Platzes in der Liga, links ist der erste Platz.
class _LeagueRankBar extends StatelessWidget {
  static const double _barHeight = 6.0;
  static const double _markerSize = 14.0;
  static const double _gap = 2.0;

  final LeagueStanding standing;

  const _LeagueRankBar({required this.standing});

  @override
  Widget build(BuildContext context) {
    final type = standing.type;
    final promotionCount = standing.level > 1 ? type.promotionCount : 0;
    final position = (standing.rank - 0.5) / standing.memberCount;

    return SizedBox(
      height: _markerSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            // Dadurch liegt die Mitte der Markierung genau auf ihrem Platz.
            padding: const EdgeInsets.symmetric(horizontal: _markerSize / 2.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_barHeight / 2.0),
              child: SizedBox(
                height: _barHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: _gap,
                  children: [
                    if (promotionCount > 0)
                      _buildZone(promotionCount, AppColors.promotion),
                    _buildZone(
                      type.size - promotionCount - type.relegationCount,
                      AppColors.outline,
                    ),
                    _buildZone(type.relegationCount, AppColors.error),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment(position * 2.0 - 1.0, 0.0),
            child: Container(
              width: _markerSize,
              height: _markerSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent,
                // Hebt die Markierung vom Balken ab.
                border: Border.all(color: AppColors.surface, width: _gap),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZone(int memberCount, Color color) {
    return Expanded(
      flex: memberCount,
      child: ColoredBox(color: color.withValues(alpha: 0.7)),
    );
  }
}

class _LeagueZoneLabel extends StatelessWidget {
  final LeagueStanding standing;

  const _LeagueZoneLabel({required this.standing});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final placesToPromotion = standing.rank - standing.type.promotionCount;
    final (icon, color, text) = switch (calculateLeagueZone(standing)) {
      LeagueZone.promotion => (
        Icons.arrow_upward_rounded,
        AppColors.promotion,
        t.translate('league_promotion_zone'),
      ),
      LeagueZone.relegation => (
        Icons.arrow_downward_rounded,
        AppColors.error,
        t.translate('league_relegation_zone'),
      ),
      LeagueZone.stay when standing.level == 1 => (
        Icons.star_rounded,
        AppColors.accent,
        t.translate('league_top_level'),
      ),
      LeagueZone.stay => (
        Icons.trending_up_rounded,
        AppColors.mutedText,
        placesToPromotion == 1
            ? t.translate('league_one_place_to_promotion')
            : t
                  .translate('league_places_to_promotion')
                  .replaceAll('{count}', '$placesToPromotion'),
      ),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16.0, color: color),
        const SizedBox(width: 6.0),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12.0, color: AppColors.mutedText),
          ),
        ),
      ],
    );
  }
}
