import 'package:flutter/material.dart';

import '../../../../core/widgets/info_view.dart';
import '../../../../data/helper_models/home_tab.dart';
import '../../../../l10n/app_localizations.dart';

/// Platzhalter für die Ranglisten der Ligen.
class LeagueRankingPage extends StatelessWidget {
  const LeagueRankingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return InfoView(
      icon: HomeTab.leagues.icon,
      title: t.translate('league_coming_soon_title'),
      description: t.translate('league_coming_soon_description'),
    );
  }
}
