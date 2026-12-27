import 'package:flutter/material.dart';

import '../../../../core/widgets/info_view.dart';
import '../../../../data/helper_models/runner.dart';
import '../../../../l10n/app_localizations.dart';

/// Platzhalter für das Profil eines Läufers.
class RunnerProfilePage extends StatelessWidget {
  final Runner runner;

  const RunnerProfilePage({super.key, required this.runner});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(t.translate('profile_title'))),
      body: InfoView(
        icon: Icons.person_rounded,
        title: runner.name,
        description: t.translate('profile_coming_soon_description'),
      ),
    );
  }
}
