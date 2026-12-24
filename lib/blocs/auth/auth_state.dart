import 'package:equatable/equatable.dart';

/// Aktion, zu der ein [AuthState] gehört.
///
/// Mehrere Seiten nutzen denselben AuthBloc. Über die Aktion reagiert jede
/// Seite nur auf die States, die sie selbst ausgelöst hat.
enum AuthAction {
  login,
  register,
  confirmationEmail,
  googleSignIn,
  guestSignIn,
  passwordReset,
  passwordUpdate,
  signOut,
}

sealed class AuthState extends Equatable {
  /// Im Ausgangszustand `null`.
  final AuthAction? action;

  const AuthState([this.action]);

  @override
  List<Object?> get props => [action];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading(AuthAction super.action);
}

final class AuthSuccess extends AuthState {
  const AuthSuccess(AuthAction super.action);
}

/// Das Konto ist angelegt, der Benutzer muss aber noch seine E-Mail-Adresse
/// bestätigen.
final class AuthConfirmationRequired extends AuthState {
  const AuthConfirmationRequired() : super(AuthAction.register);
}

final class AuthFailure extends AuthState {
  /// Übersetzungsschlüssel der Fehlermeldung.
  final String messageKey;

  const AuthFailure(AuthAction super.action, this.messageKey);

  @override
  List<Object?> get props => [action, messageKey];
}
