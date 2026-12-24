/// Fehlerarten der Authentifizierung, unabhängig von Supabase.
enum AuthErrorType {
  invalidCredentials,
  emailNotConfirmed,
  invalidEmail,
  userAlreadyExists,
  weakPassword,
  samePassword,

  /// Zu viele Anfragen oder E-Mails in kurzer Zeit.
  rateLimited,

  /// Ein Link aus einer E-Mail ist abgelaufen oder wurde schon benutzt.
  linkExpired,
  noConnection,
  unknown,
}

/// Fehler, den das AuthRepository wirft.
class AuthRequestException implements Exception {
  final AuthErrorType type;

  const AuthRequestException(this.type);

  @override
  String toString() => 'AuthRequestException($type)';
}
