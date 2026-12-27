import 'package:flutter/material.dart';

import '../../../../core/widgets/info_view.dart';
import '../../../../data/helper_models/home_tab.dart';
import '../../../../l10n/app_localizations.dart';

/// Platzhalter für die Seite des eigenen Clubs.
class ClubPage extends StatelessWidget {
  const ClubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return InfoView(
      icon: HomeTab.club.icon,
      title: t.translate('club_coming_soon_title'),
      description: t.translate('club_coming_soon_description'),
    );
  }
}
