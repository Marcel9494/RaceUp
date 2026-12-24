import 'package:flutter/material.dart';

import '../../../../../core/consts/route_consts.dart';
import '../../../../../core/styles/app_colors.dart';
import '../../../../../l10n/app_localizations.dart';

/// Hinweis, dass der Link zum Zurücksetzen des Passworts abgelaufen ist, mit
/// der Möglichkeit, direkt einen neuen anzufordern.
Future<void> showResetLinkExpiredDialog(BuildContext context) async {
  final t = AppLocalizations.of(context);
  final isNewLinkRequested = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.translate('auth_reset_link_expired_title')),
      content: Text(t.translate('auth_reset_link_expired_description')),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(foregroundColor: AppColors.mutedText),
          child: Text(t.translate('auth_cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(t.translate('auth_request_new_link')),
        ),
      ],
    ),
  );
  if (isNewLinkRequested == true && context.mounted) {
    Navigator.of(context).pushNamed(forgotPasswordRoute);
  }
}
