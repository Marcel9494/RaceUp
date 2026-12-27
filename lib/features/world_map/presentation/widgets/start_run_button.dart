import 'package:flutter/material.dart';

import '../../../../core/consts/route_consts.dart';
import '../../../../core/styles/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// Startet einen neuen Lauf.
class StartRunButton extends StatelessWidget {
  const StartRunButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: null,
      onPressed: () => Navigator.of(context).pushNamed(runRecordingRoute),
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.onAccent,
      icon: const Icon(Icons.play_arrow_rounded),
      label: Text(AppLocalizations.of(context).translate('world_map_start_run')),
    );
  }
}
