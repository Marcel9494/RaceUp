import 'package:flutter/material.dart';

import '../../../../core/styles/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// Springt auf der Karte zum eigenen Standort.
///
/// Zeigt während der Ortung einen Ladekreis statt des Icons.
class CurrentPositionButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const CurrentPositionButton({
    super.key,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: null,
      onPressed: isLoading ? null : onPressed,
      tooltip: AppLocalizations.of(
        context,
      ).translate('world_map_current_position_button'),
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.accent,
      shape: const CircleBorder(side: BorderSide(color: AppColors.outline)),
      child: isLoading
          ? const SizedBox.square(
              dimension: 20.0,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : const Icon(Icons.my_location_rounded),
    );
  }
}
