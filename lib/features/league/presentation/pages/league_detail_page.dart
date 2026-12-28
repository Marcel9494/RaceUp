import 'package:flutter/material.dart';

import '../../../../core/widgets/info_view.dart';
import '../../../../data/helper_models/home_tab.dart';
import '../../../../data/helper_models/league/league_preview.dart';
import '../../../../l10n/app_localizations.dart';

/// Platzhalter für die Rangliste einer bestimmten Liga.
class LeagueDetailPage extends StatelessWidget {
  final LeaguePreview league;

  const LeagueDetailPage({super.key, required this.league});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final scope = t.translate('league_scope_${league.scope.name}');
    final level = t
        .translate('league_level')
        .replaceAll('{level}', '${league.level}');

    return Scaffold(
      appBar: AppBar(title: Text(t.translate('league_detail_title'))),
      body: InfoView(
        icon: HomeTab.leagues.icon,
        title: '$level · $scope',
        description: t.translate('league_detail_coming_soon_description'),
      ),
    );
  }
}
