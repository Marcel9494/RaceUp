import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../styles/app_colors.dart';

/// Fragt nach, ob sich der Benutzer wirklich abmelden möchte.
///
/// Gäste verlieren dabei ihr Konto und bekommen deshalb eine Warnung. Gibt beim
/// Bestätigen `true` zurück.
Future<bool> showSignOutDialog(
  BuildContext context, {
  required bool isGuest,
}) async {
  final t = AppLocalizations.of(context);
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.translate('auth_sign_out_title')),
      content: Text(
        t.translate(
          isGuest
              ? 'auth_sign_out_guest_description'
              : 'auth_sign_out_description',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(foregroundColor: AppColors.mutedText),
          child: Text(t.translate('auth_cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: Text(t.translate('auth_sign_out')),
        ),
      ],
    ),
  );
  return isConfirmed ?? false;
}
