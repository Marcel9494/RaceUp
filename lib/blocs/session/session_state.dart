import 'package:equatable/equatable.dart';

/// Wofür ein abgelaufener oder schon benutzter Link gedacht war.
enum ExpiredLinkType { passwordReset, emailConfirmation }

sealed class SessionState extends Equatable {
  const SessionState();

  @override
  List<Object?> get props => [];
}

/// Es ist noch nicht bekannt, ob jemand angemeldet ist.
final class SessionInitial extends SessionState {
  const SessionInitial();
}

final class SessionSignedOut extends SessionState {
  /// Gesetzt, wenn die App über einen abgelaufenen Link geöffnet wurde.
  final ExpiredLinkType? expiredLink;

  const SessionSignedOut({this.expiredLink});

  @override
  List<Object?> get props => [expiredLink];
}

final class SessionSignedIn extends SessionState {
  final String userId;

  const SessionSignedIn({required this.userId});

  @override
  List<Object?> get props => [userId];
}

/// Der Benutzer muss ein neues Passwort festlegen.
final class SessionPasswordRecovery extends SessionState {
  const SessionPasswordRecovery();
}
