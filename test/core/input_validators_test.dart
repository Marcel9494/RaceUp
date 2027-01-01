import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/core/utils/user/input_validators.dart';

void main() {
  test('prüft eine neue E-Mail-Adresse', () {
    String? validate(String input) =>
        validateNewEmailInput(input, currentEmail: 'lena@example.com');

    expect(validate('neu@example.com'), isNull);
    expect(validate(' Lena@Example.com '), 'change_email_same_email_error');
    expect(validate('keine-adresse'), 'auth_invalid_email_error');
    expect(validate(''), 'auth_empty_email_error');
  });

  test('erlaubt eine leere Adresse für Rückfragen', () {
    expect(validateOptionalEmailInput(' '), isNull);
    expect(validateOptionalEmailInput('lena@example.com'), isNull);
    expect(
      validateOptionalEmailInput('keine-adresse'),
      'auth_invalid_email_error',
    );
  });

  test('verlangt beim Feedback Titel und Beschreibung', () {
    expect(validateFeedbackTitleInput(' '), 'feedback_empty_subject_error');
    expect(validateFeedbackTitleInput('Idee'), isNull);
    expect(validateFeedbackMessageInput(''), 'feedback_empty_message_error');
    expect(validateFeedbackMessageInput('Mehr Karten'), isNull);
  });
}
