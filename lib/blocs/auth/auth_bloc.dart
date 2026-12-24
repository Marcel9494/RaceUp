import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/auth_request_exception.dart';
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
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthConfirmationEmailRequested>(
      (event, emit) => _perform(
        AuthAction.confirmationEmail,
        emit,
        () => authRepository.resendConfirmationEmail(event.email.trim()),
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
        () =>
            authRepository.signInAnonymously(countryCode: event.countryCode),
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

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    var isSignedIn = true;
    await _perform(
      AuthAction.register,
      emit,
      () async {
        isSignedIn = await authRepository.signUp(
          firstName: event.firstName.trim(),
          email: event.email.trim(),
          password: event.password,
          countryCode: event.countryCode,
        );
      },
      successState: () => isSignedIn
          ? const AuthSuccess(AuthAction.register)
          : const AuthConfirmationRequired(),
    );
  }

  Future<void> _perform(
    AuthAction action,
    Emitter<AuthState> emit,
    Future<void> Function() request, {
    AuthState Function()? successState,
  }) async {
    emit(AuthLoading(action));
    try {
      await request();
      emit(successState?.call() ?? AuthSuccess(action));
    } on AuthRequestException catch (exception) {
      emit(AuthFailure(action, _messageKeyFor(exception.type)));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(AuthFailure(action, _messageKeyFor(AuthErrorType.unknown)));
    }
  }

  String _messageKeyFor(AuthErrorType type) {
    return switch (type) {
      AuthErrorType.invalidCredentials => 'auth_invalid_credentials_error',
      AuthErrorType.emailNotConfirmed => 'auth_email_not_confirmed_error',
      AuthErrorType.invalidEmail => 'auth_invalid_email_error',
      AuthErrorType.userAlreadyExists => 'auth_user_already_exists_error',
      AuthErrorType.weakPassword => 'auth_weak_password_error',
      AuthErrorType.samePassword => 'auth_same_password_error',
      AuthErrorType.rateLimited => 'auth_rate_limited_error',
      AuthErrorType.noConnection => 'auth_no_connection_error',
      AuthErrorType.linkExpired ||
      AuthErrorType.unknown => 'auth_unknown_error',
    };
  }
}
