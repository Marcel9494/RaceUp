import 'package:flutter/material.dart';

import '../../../../core/widgets/info_view.dart';
import '../../../../data/helper_models/club_preview.dart';
import '../../../../data/helper_models/home_tab.dart';
import '../../../../l10n/app_localizations.dart';

/// Platzhalter für die Seite eines bestimmten Clubs.
class ClubDetailPage extends StatelessWidget {
  final ClubPreview club;

  const ClubDetailPage({super.key, required this.club});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t.translate('club_detail_title'))),
      body: InfoView(
        icon: HomeTab.club.icon,
        title: club.name,
        description: t.translate('club_detail_coming_soon_description'),
      ),
    );
  }
}
