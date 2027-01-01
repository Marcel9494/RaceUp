import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/messages/auth_error_message.dart';
import '../../data/helper_models/auth_account.dart';
import '../../data/helper_models/exceptions/auth_request_exception.dart';
import '../../data/repositories/auth_repository.dart';
import 'account_event.dart';
import 'account_state.dart';

/// Ändert und löscht das Konto des angemeldeten Benutzers.
class AccountBloc extends Bloc<AccountEvent, AccountState> {
  final AuthRepository authRepository;

  AccountBloc({required this.authRepository}) : super(const AccountInitial()) {
    on<WatchAccount>(_onWatchAccount);
    on<ChangeEmail>(
      (event, emit) => _perform(
        AccountAction.emailChange,
        emit,
        () => authRepository.updateEmail(event.email.trim()),
      ),
    );
    on<DeleteAccount>(
      (event, emit) => _perform(AccountAction.deletion, emit, () async {
        await authRepository.deleteAccount();
        return null;
      }),
    );
  }

  Future<void> _onWatchAccount(
    WatchAccount event,
    Emitter<AccountState> emit,
  ) async {
    await emit.onEach<AuthAccount?>(
      authRepository.watchAccount(),
      onData: (account) {
        final currentState = state;
        emit(switch (currentState) {
          _ when account == null => const AccountInitial(),
          // Das Ergebnis meldet die Anfrage, die gerade läuft.
          AccountLoading(:final action) => AccountLoading(account, action),
          _ => AccountLoaded(account),
        });
      },
      // Fehler bei der Anmeldung behandelt der SessionBloc.
      onError: (error, stackTrace) {},
    );
  }

  /// [request] gibt das geänderte Konto zurück oder `null`, wenn es gelöscht
  /// ist.
  Future<void> _perform(
    AccountAction action,
    Emitter<AccountState> emit,
    Future<AuthAccount?> Function() request,
  ) async {
    emit(AccountLoading(state.account, action));
    try {
      final account = await request();
      emit(account == null ? const AccountInitial() : AccountLoaded(account));
    } on AuthRequestException catch (exception) {
      _emitFailure(emit, action, exception.type);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      _emitFailure(emit, action, AuthErrorType.unknown);
    }
  }

  void _emitFailure(
    Emitter<AccountState> emit,
    AccountAction action,
    AuthErrorType type,
  ) {
    emit(AccountFailure(state.account, action, authErrorMessageKey(type)));
  }
}
