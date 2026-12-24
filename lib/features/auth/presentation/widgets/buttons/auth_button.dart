import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';

/// Hauptaktion einer Authentifizierungsseite in der Signalfarbe.
///
/// Zeigt während einer Anfrage einen Ladekreis statt des Textes.
class AuthButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;

  const AuthButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onAccent,
        disabledBackgroundColor: AppColors.accent.withValues(alpha: 0.5),
        side: BorderSide.none,
      ),
      child: isLoading
          ? const SizedBox.square(
              dimension: 20.0,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.onAccent,
              ),
            )
          : Text(text),
    );
  }
}
