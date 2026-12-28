import 'package:equatable/equatable.dart';

import '../../data/helper_models/exceptions/auth_request_exception.dart';

sealed class SessionEvent extends Equatable {
  const SessionEvent();

  @override
  List<Object?> get props => [];
}

/// Beginnt beim Start der App, die Anmeldung zu beobachten.
final class WatchSession extends SessionEvent {
  const WatchSession();
}

/// Beim Prüfen der Anmeldung oder beim Öffnen eines Links trat ein Fehler auf.
final class SessionErrorReceived extends SessionEvent {
  final AuthErrorType type;

  const SessionErrorReceived({required this.type});

  @override
  List<Object?> get props => [type];
}
