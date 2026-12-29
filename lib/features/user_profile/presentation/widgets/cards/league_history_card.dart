import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/date_formatter.dart';
import '../../../../../core/utils/league_scope_name.dart';
import '../../../../../core/widgets/surface_card.dart';
import '../../../../../data/helper_models/league/league_scope.dart';
import '../../../../../data/helper_models/league/league_season.dart';
import '../../../../../l10n/app_localizations.dart';
import '../layout/profile_toggle.dart';

/// Zeigt die Ergebnisse der abgeschlossenen Saisons.
class LeagueHistoryCard extends StatefulWidget {
  final Map<LeagueScope, List<LeagueSeason>> histories;

  /// Land (ISO 3166-1) der nationalen Liga.
  final String? countryCode;

  const LeagueHistoryCard({
    super.key,
    required this.histories,
    required this.countryCode,
  });

  @override
  State<LeagueHistoryCard> createState() => _LeagueHistoryCardState();
}

class _LeagueHistoryCardState extends State<LeagueHistoryCard> {
  /// Weitere Saisons erscheinen erst auf Wunsch, damit die Seite kurz bleibt.
  static const int _collapsedCount = 5;

  LeagueScope _scope = LeagueScope.national;
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final seasons = widget.histories[_scope] ?? const <LeagueSeason>[];
    final visibleSeasons = _isExpanded
        ? seasons
        : seasons.take(_collapsedCount).toList();

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileToggle(
            labels: {
              for (final scope in LeagueScope.values)
                scope: leagueScopeName(
                  t,
                  scope,
                  countryCode: widget.countryCode,
                ),
            },
            selected: _scope,
            onChanged: (scope) => setState(() => _scope = scope),
          ),
          const SizedBox(height: 8.0),
          if (seasons.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Text(
                t.translate('user_profile_no_history'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.mutedText),
              ),
            ),
          for (final (index, season) in visibleSeasons.indexed) ...[
            if (index > 0) const Divider(height: 1.0, color: AppColors.outline),
            _LeagueSeasonRow(season: season),
          ],
          if (seasons.length > _collapsedCount)
            TextButton(
              onPressed: () => setState(() => _isExpanded = !_isExpanded),
              child: Text(
                t.translate(
                  _isExpanded
                      ? 'user_profile_show_less'
                      : 'user_profile_show_all',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LeagueSeasonRow extends StatelessWidget {
  final LeagueSeason season;

  const _LeagueSeasonRow({required this.season});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final (icon, color, resultKey) = switch (season.result) {
      LeagueResult.promoted => (
        Icons.arrow_upward_rounded,
        AppColors.promotion,
        'league_result_promoted',
      ),
      LeagueResult.stayed => (
        Icons.remove_rounded,
        AppColors.mutedText,
        'league_result_stayed',
      ),
      LeagueResult.relegated => (
        Icons.arrow_downward_rounded,
        AppColors.error,
        'league_result_relegated',
      ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16.0,
            backgroundColor: color.withValues(alpha: 0.14),
            foregroundColor: color,
            child: Icon(icon, size: 18.0),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatMonth(season.seasonStart, t.locale),
                  style: const TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  t.translate(resultKey),
                  style: const TextStyle(
                    fontSize: 13.0,
                    color: AppColors.mutedText,
                  ),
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
                    .translate('league_level')
                    .replaceAll('{level}', '${season.level}'),
                style: const TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                t
                    .translate('league_final_rank')
                    .replaceAll('{rank}', '${season.rank}'),
                style: const TextStyle(
                  fontSize: 13.0,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
