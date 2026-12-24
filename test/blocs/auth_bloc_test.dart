import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/auth/auth_bloc.dart';
import 'package:race_up/blocs/auth/auth_event.dart';
import 'package:race_up/blocs/auth/auth_state.dart';
import 'package:race_up/data/models/auth_request_exception.dart';

import '../fakes/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late AuthBloc bloc;

  setUp(() {
    repository = FakeAuthRepository();
    bloc = AuthBloc(authRepository: repository);
  });

  tearDown(() => bloc.close());

  const loginEvent = AuthLoginRequested(
    email: 'lena@example.com',
    password: 'geheim123',
  );
  const registerEvent = AuthRegisterRequested(
    firstName: 'Lena',
    email: 'lena@example.com',
    password: 'geheim123',
  );

  Future<void> expectStates(AuthEvent event, List<AuthState> states) async {
    final expectation = expectLater(bloc.stream, emitsInOrder(states));
    bloc.add(event);
    await expectation;
  }

  test('meldet einen Benutzer an', () async {
    await expectStates(loginEvent, const [
      AuthLoading(AuthAction.login),
      AuthSuccess(AuthAction.login),
    ]);
  });

  test('meldet falsche Anmeldedaten', () async {
    repository.nextError = AuthErrorType.invalidCredentials;
    await expectStates(loginEvent, const [
      AuthLoading(AuthAction.login),
      AuthFailure(AuthAction.login, 'auth_invalid_credentials_error'),
    ]);
  });

  test('registriert einen Benutzer', () async {
    await expectStates(registerEvent, const [
      AuthLoading(AuthAction.register),
      AuthSuccess(AuthAction.register),
    ]);
  });

  test('verlangt nach der Registrierung die Bestätigung der E-Mail', () async {
    repository.isConfirmationRequired = true;
    await expectStates(registerEvent, const [
      AuthLoading(AuthAction.register),
      AuthConfirmationRequired(),
    ]);
  });

  test('meldet eine schon registrierte E-Mail-Adresse', () async {
    repository.nextError = AuthErrorType.userAlreadyExists;
    await expectStates(registerEvent, const [
      AuthLoading(AuthAction.register),
      AuthFailure(AuthAction.register, 'auth_user_already_exists_error'),
    ]);
  });

  test('meldet einen Gast an', () async {
    await expectStates(const AuthGuestSignInRequested(), const [
      AuthLoading(AuthAction.guestSignIn),
      AuthSuccess(AuthAction.guestSignIn),
    ]);
  });

  test('fordert einen Link zum Zurücksetzen des Passworts an', () async {
    await expectStates(
      const AuthPasswordResetRequested(email: 'lena@example.com'),
      const [
        AuthLoading(AuthAction.passwordReset),
        AuthSuccess(AuthAction.passwordReset),
      ],
    );
  });
}
