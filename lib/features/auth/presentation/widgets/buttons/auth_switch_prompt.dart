import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';

/// Frage mit hervorgehobener Aktion, z. B. „Noch kein Konto? Jetzt registrieren“.
class AuthSwitchPrompt extends StatelessWidget {
  final String question;
  final String actionText;

  /// `null` deaktiviert die Aktion, z. B. während einer Anfrage.
  final VoidCallback? onPressed;

  const AuthSwitchPrompt({
    super.key,
    required this.question,
    required this.actionText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          question,
          style: const TextStyle(fontSize: 14.0, color: AppColors.mutedText),
        ),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            textStyle: const TextStyle(
              fontSize: 14.0,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(actionText),
        ),
      ],
    );
  }
}
