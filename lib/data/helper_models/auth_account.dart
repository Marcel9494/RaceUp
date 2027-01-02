import 'package:equatable/equatable.dart';

/// Zugangsdaten des angemeldeten Benutzers.
class AuthAccount extends Equatable {
  /// `null` bei Gästen.
  final String? email;

  /// Neue E-Mail-Adresse, die der Benutzer noch bestätigen muss.
  final String? pendingEmail;

  /// Ob sich der Benutzer mit E-Mail-Adresse und Passwort anmeldet, also nicht
  /// als Gast oder über Google.
  final bool hasEmailLogin;

  const AuthAccount({
    this.email,
    this.pendingEmail,
    this.hasEmailLogin = false,
  });

  /// Gäste kommen nach dem Abmelden nicht mehr an ihr Konto.
  bool get isGuest => email == null;

  @override
  List<Object?> get props => [email, pendingEmail, hasEmailLogin];
}
