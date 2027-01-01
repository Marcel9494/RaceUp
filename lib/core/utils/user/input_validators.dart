import 'package:email_validator/email_validator.dart';

const int minPasswordLength = 6;
const int maxNameLength = 50;

// Müssen zu den Grenzen in der Tabelle `user_feedback` passen.
const int maxFeedbackTitleLength = 100;
const int maxFeedbackMessageLength = 2000;

// Die Funktionen geben den Übersetzungsschlüssel des Fehlers zurück oder
// `null`, wenn die Eingabe gültig ist.

String? validateNameInput(String? input) {
  return (input ?? '').trim().isEmpty ? 'auth_empty_name_error' : null;
}

String? validateEmailInput(String? input) {
  final email = (input ?? '').trim();
  if (email.isEmpty) {
    return 'auth_empty_email_error';
  }
  return EmailValidator.validate(email) ? null : 'auth_invalid_email_error';
}

/// Prüft eine neue E-Mail-Adresse, die sich von [currentEmail] unterscheiden
/// muss.
String? validateNewEmailInput(String? input, {required String? currentEmail}) {
  final email = (input ?? '').trim();
  // Supabase unterscheidet nicht zwischen Groß- und Kleinschreibung.
  return email.isNotEmpty && email.toLowerCase() == currentEmail?.toLowerCase()
      ? 'change_email_same_email_error'
      : validateEmailInput(input);
}

/// Prüft eine E-Mail-Adresse, die auch leer bleiben darf.
String? validateOptionalEmailInput(String? input) {
  return (input ?? '').trim().isEmpty ? null : validateEmailInput(input);
}

String? validateFeedbackTitleInput(String? input) {
  return (input ?? '').trim().isEmpty ? 'feedback_empty_subject_error' : null;
}

String? validateFeedbackMessageInput(String? input) {
  return (input ?? '').trim().isEmpty ? 'feedback_empty_message_error' : null;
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
