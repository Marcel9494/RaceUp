import 'package:email_validator/email_validator.dart';

const int minPasswordLength = 6;
const int maxNameLength = 50;

// Die Funktionen geben den Übersetzungsschlüssel des Fehlers zurück oder
// `null`, wenn die Eingabe gültig ist.

String? validateFirstNameInput(String? input) {
  return (input ?? '').trim().isEmpty ? 'auth_empty_first_name_error' : null;
}

String? validateEmailInput(String? input) {
  final email = (input ?? '').trim();
  if (email.isEmpty) {
    return 'auth_empty_email_error';
  }
  return EmailValidator.validate(email) ? null : 'auth_invalid_email_error';
}

String? validatePasswordInput(String? input) {
  final password = input ?? '';
  if (password.isEmpty) {
    return 'auth_empty_password_error';
  }
  return password.length < minPasswordLength
      ? 'auth_short_password_error'
      : null;
}
