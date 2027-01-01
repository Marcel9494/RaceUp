import 'package:flutter_test/flutter_test.dart';
import 'package:race_up/blocs/account/account_bloc.dart';
import 'package:race_up/blocs/account/account_event.dart';
import 'package:race_up/blocs/account/account_state.dart';
import 'package:race_up/data/helper_models/auth_account.dart';
import 'package:race_up/data/helper_models/auth_session.dart';
import 'package:race_up/data/helper_models/exceptions/auth_request_exception.dart';

import '../fakes/fake_auth_repository.dart';

void main() {
  const account = AuthAccount(email: 'lena@example.com', hasEmailLogin: true);

  late FakeAuthRepository repository;
  late AccountBloc bloc;

  setUp(() async {
    repository = FakeAuthRepository()
      ..currentUserId = FakeAuthRepository.userId;
    bloc = AccountBloc(authRepository: repository)..add(const WatchAccount());
    await bloc.stream.first;
    await pumpEventQueue();
  });

  tearDown(() => bloc.close());

  Future<void> expectStates(
    AccountEvent event,
    List<AccountState> states,
  ) async {
    final expectation = expectLater(bloc.stream, emitsInOrder(states));
    bloc.add(event);
    await expectation;
  }

  test('kennt das Konto des angemeldeten Benutzers', () async {
    expect(bloc.state, const AccountLoaded(account));

    repository.addSession(AuthSessionStatus.signedOut);
    await pumpEventQueue();
    expect(bloc.state, const AccountInitial());
  });

  test('merkt sich die neue Adresse bis zur Bestätigung', () async {
    await expectStates(const ChangeEmail(email: ' neu@example.com '), const [
      AccountLoading(account, AccountAction.emailChange),
      AccountLoaded(
        AuthAccount(
          email: 'lena@example.com',
          pendingEmail: 'neu@example.com',
          hasEmailLogin: true,
        ),
      ),
    ]);

    // Der Link aus der E-Mail öffnet die App mit dem geänderten Konto.
    repository
      ..account = const AuthAccount(
        email: 'neu@example.com',
        hasEmailLogin: true,
      )
      ..addSession(AuthSessionStatus.signedIn);
    await pumpEventQueue();
    expect(bloc.state.account?.email, 'neu@example.com');
    expect(bloc.state.account?.pendingEmail, isNull);
  });

  test('meldet eine schon vergebene Adresse', () async {
    repository.nextError = AuthErrorType.userAlreadyExists;
    await expectStates(const ChangeEmail(email: 'neu@example.com'), const [
      AccountLoading(account, AccountAction.emailChange),
      AccountFailure(
        account,
        AccountAction.emailChange,
        'auth_user_already_exists_error',
      ),
    ]);
  });

  test('löscht das Konto', () async {
    await expectStates(const DeleteAccount(), const [
      AccountLoading(account, AccountAction.deletion),
      AccountInitial(),
    ]);
    expect(repository.isAccountDeleted, isTrue);
  });

  test('behält das Konto, wenn das Löschen fehlschlägt', () async {
    repository.nextError = AuthErrorType.noConnection;
    await expectStates(const DeleteAccount(), const [
      AccountLoading(account, AccountAction.deletion),
      AccountFailure(
        account,
        AccountAction.deletion,
        'auth_no_connection_error',
      ),
    ]);
    expect(repository.isAccountDeleted, isFalse);
  });
}
