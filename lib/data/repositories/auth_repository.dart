import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/consts/deep_link_consts.dart';
import '../models/auth_request_exception.dart';
import '../models/auth_session.dart';

/// Einzige Stelle mit Zugriff auf die Authentifizierung von Supabase.
///
/// Wirft bei Fehlern eine [AuthRequestException], damit die Blocs nicht von
/// Supabase abhängen.
class AuthRepository {
  GoTrueClient get _auth => Supabase.instance.client.auth;

  String? get currentUserId => _auth.currentUser?.id;

  /// Meldet jede Änderung der Anmeldung, beginnend mit dem aktuellen Stand.
  Stream<AuthSession> watchSession() {
    return _auth.onAuthStateChange.transform(
      StreamTransformer<AuthState, AuthSession>.fromHandlers(
        handleData: (authState, sink) => sink.add(_mapSession(authState)),
        handleError: (error, stackTrace, sink) =>
            sink.addError(_mapError(error), stackTrace),
      ),
    );
  }

  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    await _guard(
      () => _auth.signInWithPassword(email: email, password: password),
    );
  }

  /// Registriert einen neuen Benutzer.
  ///
  /// Gibt `true` zurück, wenn er direkt angemeldet ist, und `false`, wenn er
  /// zuerst seine E-Mail-Adresse bestätigen muss.
  Future<bool> signUp({
    required String firstName,
    required String email,
    required String password,
    String? countryCode,
  }) async {
    final response = await _guard(
      () => _auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: loginRedirectUrl,
        data: {
          'first_name': firstName,
          if (countryCode != null) 'country_code': countryCode,
        },
      ),
    );
    if (response.session != null) {
      return true;
    }
    // Ist die Bestätigung per E-Mail aktiv, meldet Supabase eine schon
    // vergebene Adresse nicht als Fehler, sondern nur über leere Identitäten.
    if (response.user?.identities?.isEmpty ?? false) {
      throw const AuthRequestException(AuthErrorType.userAlreadyExists);
    }
    return false;
  }

  Future<void> resendConfirmationEmail(String email) async {
    await _guard(
      () => _auth.resend(
        type: OtpType.signup,
        email: email,
        emailRedirectTo: loginRedirectUrl,
      ),
    );
  }

  Future<void> signInWithGoogle() async {
    final isLaunched = await _guard(
      () => _auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: loginRedirectUrl,
      ),
    );
    if (!isLaunched) {
      throw const AuthRequestException(AuthErrorType.unknown);
    }
  }

  /// Legt ein Gastkonto ohne E-Mail-Adresse und Passwort an.
  Future<void> signInAnonymously({String? countryCode}) async {
    await _guard(
      () => _auth.signInAnonymously(
        data: {if (countryCode != null) 'country_code': countryCode},
      ),
    );
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _guard(
      () => _auth.resetPasswordForEmail(
        email,
        redirectTo: passwordResetRedirectUrl,
      ),
    );
  }

  Future<void> updatePassword(String password) async {
    await _guard(() => _auth.updateUser(UserAttributes(password: password)));
  }

  Future<void> signOut() async {
    await _guard(() => _auth.signOut());
  }

  /// Prüft, ob die App zuletzt über den Link zum Zurücksetzen des Passworts
  /// geöffnet wurde.
  ///
  /// Supabase meldet bei einem abgelaufenen Link nicht, wofür er gedacht war.
  Future<bool> isLatestLinkPasswordReset() async {
    try {
      final appLinks = AppLinks();
      final latestLink =
          await appLinks.getLatestLink() ?? await appLinks.getInitialLink();
      final resetLink = Uri.parse(passwordResetRedirectUrl);
      return latestLink?.scheme == resetLink.scheme &&
          latestLink?.host == resetLink.host;
    } catch (_) {
      return false;
    }
  }

  AuthSession _mapSession(AuthState authState) {
    final userId = authState.session?.user.id;
    if (userId == null) {
      return const AuthSession(status: AuthSessionStatus.signedOut);
    }
    return AuthSession(
      status: switch (authState.event) {
        AuthChangeEvent.passwordRecovery => AuthSessionStatus.passwordRecovery,
        AuthChangeEvent.tokenRefreshed => AuthSessionStatus.refreshed,
        _ => AuthSessionStatus.signedIn,
      },
      userId: userId,
    );
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapError(error), stackTrace);
    }
  }

  AuthRequestException _mapError(Object error) {
    if (error is AuthRetryableFetchException) {
      return const AuthRequestException(AuthErrorType.noConnection);
    }
    if (error is! AuthException) {
      return const AuthRequestException(AuthErrorType.unknown);
    }
    // Bei abgelaufenen Links steht der Fehlercode im Feld statusCode.
    if (error.statusCode == 'otp_expired') {
      return const AuthRequestException(AuthErrorType.linkExpired);
    }
    return AuthRequestException(switch (error.code) {
      'invalid_credentials' => AuthErrorType.invalidCredentials,
      'email_not_confirmed' => AuthErrorType.emailNotConfirmed,
      'validation_failed' ||
      'email_address_invalid' => AuthErrorType.invalidEmail,
      'user_already_exists' ||
      'email_exists' => AuthErrorType.userAlreadyExists,
      'weak_password' => AuthErrorType.weakPassword,
      'same_password' => AuthErrorType.samePassword,
      'over_email_send_rate_limit' ||
      'over_request_rate_limit' => AuthErrorType.rateLimited,
      'otp_expired' ||
      'flow_state_expired' ||
      'flow_state_not_found' ||
      'bad_code_verifier' => AuthErrorType.linkExpired,
      _ => AuthErrorType.unknown,
    });
  }
}
