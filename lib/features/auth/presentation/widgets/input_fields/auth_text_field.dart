import 'package:flutter/material.dart';

import '../../../../../core/utils/input_validators.dart';
import '../../../../../l10n/app_localizations.dart';

/// Eingabefeld für Vorname und E-Mail-Adresse.
class AuthTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;

  /// Gibt den Übersetzungsschlüssel des Fehlers zurück oder `null`.
  final String? Function(String? input) validator;
  final Iterable<String> autofillHints;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final int? maxLength;
  final VoidCallback? onSubmitted;

  const AuthTextField.firstName({
    super.key,
    required this.controller,
    required this.label,
  }) : icon = Icons.person_rounded,
       validator = validateFirstNameInput,
       autofillHints = const [AutofillHints.givenName],
       keyboardType = TextInputType.name,
       textCapitalization = TextCapitalization.words,
       textInputAction = TextInputAction.next,
       maxLength = maxNameLength,
       onSubmitted = null;

  const AuthTextField.email({
    super.key,
    required this.controller,
    required this.label,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  }) : icon = Icons.email_rounded,
       validator = validateEmailInput,
       autofillHints = const [AutofillHints.email],
       keyboardType = TextInputType.emailAddress,
       textCapitalization = TextCapitalization.none,
       maxLength = null;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      autocorrect: false,
      maxLength: maxLength,
      onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      validator: (input) {
        final errorKey = validator(input);
        return errorKey == null ? null : t.translate(errorKey);
      },
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        counterText: '',
      ),
    );
  }
}
