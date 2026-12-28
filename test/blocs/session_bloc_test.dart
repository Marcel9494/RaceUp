import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/session/session_bloc.dart';
import 'package:race_up/blocs/session/session_event.dart';
import 'package:race_up/blocs/session/session_state.dart';
import 'package:race_up/data/helper_models/auth_session.dart';
import 'package:race_up/data/helper_models/exceptions/auth_request_exception.dart';

import '../fakes/fake_auth_repository.dart';

void main() {
  const signedIn = SessionSignedIn(userId: FakeAuthRepository.userId);

  late FakeAuthRepository repository;
  late SessionBloc bloc;

  /// Startet den Bloc und wartet, bis er die Anmeldung beobachtet.
  Future<void> startBloc() async {
    bloc = SessionBloc(authRepository: repository);
    addTearDown(bloc.close);
    bloc.add(const WatchSession());
    await bloc.stream.first;
    await pumpEventQueue();
  }

  setUp(() => repository = FakeAuthRepository());

  test('beginnt abgemeldet', () async {
    await startBloc();
    expect(bloc.state, const SessionSignedOut());
  });

  test('erkennt eine bestehende Anmeldung', () async {
    repository.currentUserId = FakeAuthRepository.userId;
    await startBloc();
    expect(bloc.state, signedIn);
  });

  test('folgt An- und Abmeldung', () async {
    await startBloc();

    repository.addSession(AuthSessionStatus.signedIn);
    await pumpEventQueue();
    expect(bloc.state, signedIn);

    repository.addSession(AuthSessionStatus.signedOut);
    await pumpEventQueue();
    expect(bloc.state, const SessionSignedOut());
  });

  test('bleibt beim Zurücksetzen, bis das Passwort gespeichert ist', () async {
    await startBloc();

    repository.addSession(AuthSessionStatus.passwordRecovery);
    await pumpEventQueue();
    expect(bloc.state, const SessionPasswordRecovery());

    repository.addSession(AuthSessionStatus.refreshed);
    await pumpEventQueue();
    expect(bloc.state, const SessionPasswordRecovery());

    repository.addSession(AuthSessionStatus.signedIn);
    await pumpEventQueue();
    expect(bloc.state, signedIn);
  });

  test('meldet einen abgelaufenen Link', () async {
    await startBloc();

    bloc.add(const SessionErrorReceived(type: AuthErrorType.linkExpired));
    await pumpEventQueue();
    expect(
      bloc.state,
      const SessionSignedOut(expiredLink: ExpiredLinkType.passwordReset),
    );
  });

  test('bleibt bei fehlender Verbindung angemeldet', () async {
    repository.currentUserId = FakeAuthRepository.userId;
    await startBloc();

    bloc.add(const SessionErrorReceived(type: AuthErrorType.noConnection));
    await pumpEventQueue();
    expect(bloc.state, signedIn);
  });
}
