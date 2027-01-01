import '../../../data/helper_models/exceptions/auth_request_exception.dart';

/// Übersetzungsschlüssel der Fehlermeldung zu einem fehlgeschlagenen Zugriff
/// auf das Konto.
String authErrorMessageKey(AuthErrorType type) {
  return switch (type) {
    AuthErrorType.invalidCredentials => 'auth_invalid_credentials_error',
    AuthErrorType.emailNotConfirmed => 'auth_email_not_confirmed_error',
    AuthErrorType.invalidEmail => 'auth_invalid_email_error',
    AuthErrorType.userAlreadyExists => 'auth_user_already_exists_error',
    AuthErrorType.weakPassword => 'auth_weak_password_error',
    AuthErrorType.samePassword => 'auth_same_password_error',
    AuthErrorType.rateLimited => 'auth_rate_limited_error',
    AuthErrorType.noConnection => 'auth_no_connection_error',
    AuthErrorType.linkExpired || AuthErrorType.unknown => 'auth_unknown_error',
  };
}
