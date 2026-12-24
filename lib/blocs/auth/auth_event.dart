import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

final class AuthRegisterRequested extends AuthEvent {
  final String firstName;
  final String email;
  final String password;

  /// Land aus den Geräteeinstellungen, falls bekannt.
  final String? countryCode;

  const AuthRegisterRequested({
    required this.firstName,
    required this.email,
    required this.password,
    this.countryCode,
  });

  @override
  List<Object?> get props => [firstName, email, password, countryCode];
}

/// Fordert die E-Mail zum Bestätigen der Adresse erneut an.
final class AuthConfirmationEmailRequested extends AuthEvent {
  final String email;

  const AuthConfirmationEmailRequested({required this.email});

  @override
  List<Object?> get props => [email];
}

final class AuthGoogleSignInRequested extends AuthEvent {
  const AuthGoogleSignInRequested();
}

/// Nutzt die App als Gast, ohne sich zu registrieren.
final class AuthGuestSignInRequested extends AuthEvent {
  /// Land aus den Geräteeinstellungen, falls bekannt.
  final String? countryCode;

  const AuthGuestSignInRequested({this.countryCode});

  @override
  List<Object?> get props => [countryCode];
}

/// Fordert die E-Mail zum Zurücksetzen des Passworts an.
final class AuthPasswordResetRequested extends AuthEvent {
  final String email;

  const AuthPasswordResetRequested({required this.email});

  @override
  List<Object?> get props => [email];
}

/// Legt nach dem Klick auf den Link aus der E-Mail ein neues Passwort fest.
final class AuthPasswordUpdateRequested extends AuthEvent {
  final String password;

  const AuthPasswordUpdateRequested({required this.password});

  @override
  List<Object?> get props => [password];
}

final class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}
