import 'package:equatable/equatable.dart';

sealed class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

/// Lädt das Profil des angemeldeten Benutzers.
final class LoadUser extends UserEvent {
  final String userId;

  /// Sprache der App und Land des Geräts, z. B. `de_AT`. Wird gespeichert, wenn
  /// im Profil noch nichts hinterlegt ist, z. B. nach der Anmeldung mit Google.
  final String deviceLocale;

  const LoadUser({required this.userId, required this.deviceLocale});

  @override
  List<Object?> get props => [userId, deviceLocale];
}

/// Übernimmt die in der App gewählte Sprache in das Profil.
final class UpdateUserLanguage extends UserEvent {
  /// Sprache (ISO 639), z. B. `en`.
  final String languageCode;

  /// Land des Geräts. Wird nur gespeichert, wenn im Profil noch keins steht.
  final String? deviceCountryCode;

  const UpdateUserLanguage({
    required this.languageCode,
    required this.deviceCountryCode,
  });

  @override
  List<Object?> get props => [languageCode, deviceCountryCode];
}

/// Der Benutzer hat den Hinweis auf das automatische Lauftracking gesehen.
final class CompleteTrackingHint extends UserEvent {
  const CompleteTrackingHint();
}
