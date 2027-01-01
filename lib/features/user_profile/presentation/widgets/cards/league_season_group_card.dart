import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/formatters/date_formatter.dart';
import '../../../../../core/utils/formatters/distance_formatter.dart';
import '../../../../../core/widgets/surface_card.dart';
import '../../../../../data/helper_models/league/league_season.dart';
import '../../../../../data/helper_models/league/league_season_group.dart';
import '../../../../../l10n/app_localizations.dart';
import '../layout/card_header.dart';

/// Zeigt alle Saisons, die ein Benutzer am Stück in einer Liga war.
class LeagueSeasonGroupCard extends StatelessWidget {
  final LeagueSeasonGroup group;

  const LeagueSeasonGroupCard({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final seasonCount = group.seasons.length;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: CardHeader(
                  icon: Icons.shield_rounded,
                  title: t
                      .translate('league_level')
                      .replaceAll('{level}', '${group.level}'),
                  isLarge: true,
                ),
              ),
              Text(
                seasonCount == 1
                    ? t.translate('league_one_season')
                    : t
                          .translate('league_season_count')
                          .replaceAll('{count}', '$seasonCount'),
                style: const TextStyle(
                  fontSize: 13.0,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6.0),
          for (final season in group.seasons) ...[
            const Divider(height: 1.0, color: AppColors.outline),
            _SeasonRow(season: season),
          ],
        ],
      ),
    );
  }
}

/// Eine Saison mit Platz, Kilometern und Anzahl der Läufe.
class _SeasonRow extends StatelessWidget {
  static const TextStyle _valueStyle = TextStyle(
    fontSize: 15.0,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle _labelStyle = TextStyle(
    fontSize: 13.0,
    color: AppColors.mutedText,
  );

  final LeagueSeason season;

  const _SeasonRow({required this.season});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final distance = formatDistance(
      season.distanceInMeters / 1000.0,
      t.locale,
      decimalDigits: 1,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8.0,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formatMonth(season.seasonStart, t.locale),
                      style: _valueStyle,
                    ),
                    if (season.isCurrent) const _CurrentSeasonBadge(),
                  ],
                ),
                Text(
                  t
                      .translate('league_final_rank')
                      .replaceAll('{rank}', '${season.rank}'),
                  style: _labelStyle,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                t
                    .translate('run_distance')
                    .replaceAll('{distance}', distance),
                style: _valueStyle,
              ),
              Text(
                season.runCount == 1
                    ? t.translate('league_season_one_run')
                    : t
                          .translate('league_season_run_count')
                          .replaceAll('{count}', '${season.runCount}'),
                style: _labelStyle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kennzeichnet die Saison, die noch läuft.
class _CurrentSeasonBadge extends StatelessWidget {
  const _CurrentSeasonBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Text(
        AppLocalizations.of(context).translate('league_current_season'),
        style: const TextStyle(
          fontSize: 12.0,
          fontWeight: FontWeight.w600,
          color: AppColors.accent,
        ),
      ),
    );
  }
}
