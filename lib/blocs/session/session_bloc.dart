import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/helper_models/auth_session.dart';
import '../../data/helper_models/exceptions/auth_request_exception.dart';
import '../../data/repositories/auth_repository.dart';
import 'session_event.dart';
import 'session_state.dart';

/// Meldet, ob ein Benutzer angemeldet ist.
class SessionBloc extends Bloc<SessionEvent, SessionState> {
  final AuthRepository authRepository;

  SessionBloc({required this.authRepository}) : super(const SessionInitial()) {
    on<WatchSession>(_onWatchSession);
    on<SessionErrorReceived>(_onSessionErrorReceived);
  }

  Future<void> _onWatchSession(
    WatchSession event,
    Emitter<SessionState> emit,
  ) async {
    await emit.onEach<AuthSession>(
      authRepository.watchSession(),
      onData: (session) => emit(_mapSession(session)),
      onError: (error, stackTrace) {
        addError(error, stackTrace);
        add(
          SessionErrorReceived(
            type: error is AuthRequestException
                ? error.type
                : AuthErrorType.unknown,
          ),
        );
      },
    );
  }

  Future<void> _onSessionErrorReceived(
    SessionErrorReceived event,
    Emitter<SessionState> emit,
  ) async {
    final userId = authRepository.currentUserId;
    if (event.type == AuthErrorType.linkExpired && userId == null) {
      final isPasswordReset = await authRepository.isLatestLinkPasswordReset();
      // Erst zurücksetzen, damit derselbe Fehler auch ein zweites Mal
      // gemeldet wird.
      emit(const SessionSignedOut());
      emit(
        SessionSignedOut(
          expiredLink: isPasswordReset
              ? ExpiredLinkType.passwordReset
              : ExpiredLinkType.login,
        ),
      );
      return;
    }
    // Andere Fehler (z. B. keine Verbindung) ändern nichts an der Anmeldung.
    if (state is SessionInitial) {
      emit(
        userId == null
            ? const SessionSignedOut()
            : SessionSignedIn(userId: userId),
      );
    }
  }

  SessionState _mapSession(AuthSession session) {
    final userId = session.userId;
    if (userId == null) {
      return const SessionSignedOut();
    }
    return switch (session.status) {
      AuthSessionStatus.signedOut => const SessionSignedOut(),
      AuthSessionStatus.passwordRecovery => const SessionPasswordRecovery(),
      AuthSessionStatus.signedIn => SessionSignedIn(userId: userId),
      // Eine Verlängerung beendet das Zurücksetzen des Passworts nicht.
      AuthSessionStatus.refreshed =>
        state is SessionPasswordRecovery
            ? state
            : SessionSignedIn(userId: userId),
    };
  }
}
