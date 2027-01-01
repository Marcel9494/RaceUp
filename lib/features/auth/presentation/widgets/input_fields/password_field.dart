import 'package:flutter/material.dart';

import '../../../../../core/utils/user/input_validators.dart';
import '../../../../../l10n/app_localizations.dart';

/// Eingabefeld für ein Passwort, das sich ein- und ausblenden lässt.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? helperText;

  /// Passwortmanager schlagen bei einem neuen Passwort ein sicheres vor.
  final bool isNewPassword;
  final TextInputAction textInputAction;

  /// Gibt den Übersetzungsschlüssel des Fehlers zurück oder `null`.
  final String? Function(String? input) validator;
  final VoidCallback? onSubmitted;

  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.helperText,
    this.isNewPassword = false,
    this.textInputAction = TextInputAction.done,
    this.validator = validatePasswordInput,
    this.onSubmitted,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _isObscured = true;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final onSubmitted = widget.onSubmitted;

    return TextFormField(
      controller: widget.controller,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autofillHints: [
        widget.isNewPassword
            ? AutofillHints.newPassword
            : AutofillHints.password,
      ],
      obscureText: _isObscured,
      onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
      validator: (input) {
        final errorKey = widget.validator(input);
        return errorKey == null ? null : t.translate(errorKey);
      },
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helperText,
        prefixIcon: const Icon(Icons.lock_rounded),
        suffixIcon: IconButton(
          onPressed: () => setState(() => _isObscured = !_isObscured),
          tooltip: t.translate(
            _isObscured ? 'auth_show_password' : 'auth_hide_password',
          ),
          icon: Icon(
            _isObscured
                ? Icons.visibility_off_rounded
                : Icons.visibility_rounded,
          ),
        ),
      ),
    );
  }
}
