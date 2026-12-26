import 'package:equatable/equatable.dart';

enum AuthSessionStatus {
  signedOut,
  signedIn,

  /// Der Benutzer hat die App über den Link zum Zurücksetzen seines Passworts
  /// geöffnet und muss ein neues Passwort festlegen.
  passwordRecovery,

  /// Die Anmeldung wurde im Hintergrund verlängert.
  refreshed,
}

/// Aktuelle Anmeldung des Benutzers.
class AuthSession extends Equatable {
  final AuthSessionStatus status;

  /// `null`, wenn niemand angemeldet ist.
  final String? userId;

  const AuthSession({required this.status, this.userId});

  @override
  List<Object?> get props => [status, userId];
}
