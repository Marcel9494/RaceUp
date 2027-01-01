import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/messages/auth_error_message.dart';
import '../../data/helper_models/exceptions/auth_request_exception.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// Führt die Aktionen der Authentifizierungsseiten aus.
///
/// Ob ein Benutzer angemeldet ist, meldet der SessionBloc.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(const AuthInitial()) {
    on<AuthLoginRequested>(
      (event, emit) => _perform(
        AuthAction.login,
        emit,
        () => authRepository.signInWithPassword(
          email: event.email.trim(),
          password: event.password,
        ),
      ),
    );
    on<AuthRegisterRequested>(
      (event, emit) => _perform(
        AuthAction.register,
        emit,
        () => authRepository.signUp(
          name: event.name.trim(),
          email: event.email.trim(),
          password: event.password,
          locale: event.locale,
        ),
      ),
    );
    on<AuthGoogleSignInRequested>(
      (event, emit) => _perform(
        AuthAction.googleSignIn,
        emit,
        authRepository.signInWithGoogle,
      ),
    );
    on<AuthGuestSignInRequested>(
      (event, emit) => _perform(
        AuthAction.guestSignIn,
        emit,
        () => authRepository.signInAnonymously(locale: event.locale),
      ),
    );
    on<AuthPasswordResetRequested>(
      (event, emit) => _perform(
        AuthAction.passwordReset,
        emit,
        () => authRepository.sendPasswordResetEmail(event.email.trim()),
      ),
    );
    on<AuthPasswordUpdateRequested>(
      (event, emit) => _perform(
        AuthAction.passwordUpdate,
        emit,
        () => authRepository.updatePassword(event.password),
      ),
    );
    on<AuthSignOutRequested>(
      (event, emit) =>
          _perform(AuthAction.signOut, emit, authRepository.signOut),
    );
  }

  Future<void> _perform(
    AuthAction action,
    Emitter<AuthState> emit,
    Future<void> Function() request,
  ) async {
    emit(AuthLoading(action));
    try {
      await request();
      emit(AuthSuccess(action));
    } on AuthRequestException catch (exception) {
      emit(AuthFailure(action, authErrorMessageKey(exception.type)));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(AuthFailure(action, authErrorMessageKey(AuthErrorType.unknown)));
    }
  }
}
