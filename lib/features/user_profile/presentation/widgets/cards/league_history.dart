import 'package:flutter/material.dart';

import '../../../../../core/consts/layout_consts.dart';
import '../../../../../core/styles/app_colors.dart';
import '../../../../../core/utils/league/league_scope_name.dart';
import '../../../../../core/utils/league/league_season_grouper.dart';
import '../../../../../data/helper_models/league/league_scope.dart';
import '../../../../../data/helper_models/league/league_season.dart';
import '../../../../../data/helper_models/league/league_standing.dart';
import '../../../../../data/helper_models/profile/season_statistics.dart';
import '../../../../../l10n/app_localizations.dart';
import '../layout/league_change_marker.dart';
import '../layout/profile_toggle.dart';
import 'league_season_group_card.dart';

/// Zeigt die aktuelle und die abgeschlossenen Saisons, die neueste zuerst.
///
/// Aufeinanderfolgende Saisons in derselben Liga stehen in einer Karte. Darüber
/// ist zu sehen, wohin der Benutzer danach auf- oder abgestiegen ist.
class LeagueHistory extends StatefulWidget {
  final Map<LeagueScope, LeagueStanding> standings;

  /// Abgeschlossene Saisons, die neueste zuerst.
  final Map<LeagueScope, List<LeagueSeason>> histories;

  /// Kilometer und Läufe der aktuellen Saison.
  final SeasonStatistics currentSeason;

  /// Land (ISO 3166-1) der nationalen Liga.
  final String? countryCode;

  const LeagueHistory({
    super.key,
    required this.standings,
    required this.histories,
    required this.currentSeason,
    required this.countryCode,
  });

  @override
  State<LeagueHistory> createState() => _LeagueHistoryState();
}

class _LeagueHistoryState extends State<LeagueHistory> {
  /// Weitere Ligen erscheinen erst auf Wunsch, damit die Seite kurz bleibt.
  static const int _collapsedCount = 4;

  LeagueScope _scope = LeagueScope.national;
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final standing = widget.standings[_scope];
    final groups = groupSeasonsByLeague([
      if (standing != null) createCurrentSeason(standing, widget.currentSeason),
      ...?widget.histories[_scope],
    ]);
    final visibleGroups = _isExpanded ? groups : groups.take(_collapsedCount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: cardSpacing,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: contentPadding - cardMargin,
          ),
          child: ProfileToggle(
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
        ),
        if (groups.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Text(
              t.translate('user_profile_no_history'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.mutedText),
            ),
          ),
        for (final group in visibleGroups) ...[
          if (group.nextLevel case final nextLevel?)
            LeagueChangeMarker(
              isPromotion: group.result == LeagueResult.promoted,
              newLevel: nextLevel,
            ),
          LeagueSeasonGroupCard(group: group),
        ],
        if (groups.length > _collapsedCount)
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
    );
  }
}
