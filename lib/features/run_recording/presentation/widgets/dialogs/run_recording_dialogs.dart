import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';

enum FinishRunChoice { finish, discard }

/// Fragt nach, damit ein Lauf nicht aus Versehen endet.
///
/// Gibt `null` zurück, wenn der Benutzer weiterlaufen möchte.
Future<FinishRunChoice?> showFinishRunDialog(BuildContext context) {
  final t = AppLocalizations.of(context);
  return showDialog<FinishRunChoice>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.translate('run_recording_finish_dialog_title')),
      content: Text(t.translate('run_recording_finish_dialog_description')),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(FinishRunChoice.discard),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: Text(t.translate('run_recording_discard')),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(foregroundColor: AppColors.mutedText),
          child: Text(t.translate('run_recording_continue')),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(FinishRunChoice.finish),
          child: Text(t.translate('run_recording_finish')),
        ),
      ],
    ),
  );
}

/// Fragt nach, bevor ein Lauf endgültig verloren geht.
Future<bool> showDiscardRunDialog(BuildContext context) async {
  final t = AppLocalizations.of(context);
  final isDiscarded = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.translate('run_recording_discard_dialog_title')),
      content: Text(t.translate('run_recording_discard_dialog_description')),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(foregroundColor: AppColors.mutedText),
          child: Text(t.translate('run_recording_cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: Text(t.translate('run_recording_discard')),
        ),
      ],
    ),
  );
  return isDiscarded ?? false;
}
