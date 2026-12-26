import 'package:flutter/material.dart';

import '../../../../../core/styles/app_colors.dart';

/// Button der Authentifizierungsseiten.
///
/// [isPrimary] hebt die Hauptaktion in der Signalfarbe hervor, alle weiteren
/// Aktionen sind zurückhaltender dargestellt.
/// Zeigt während einer Anfrage einen Ladekreis statt des Textes.
class AuthButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isPrimary;

  const AuthButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isPrimary = true,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isPrimary
        ? AppColors.accent
        : Colors.white.withValues(alpha: 0.08);
    final foregroundColor = isPrimary ? AppColors.onAccent : AppColors.text;

    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        disabledBackgroundColor: isPrimary
            ? AppColors.accent.withValues(alpha: 0.5)
            : backgroundColor,
        side: BorderSide.none,
      ),
      child: isLoading
          ? SizedBox.square(
              dimension: 20.0,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: foregroundColor,
              ),
            )
          : Text(text),
    );
  }
}
