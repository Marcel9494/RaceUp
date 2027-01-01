import 'dart:async';
import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/consts/deep_link_consts.dart';
import '../helper_models/auth_account.dart';
import '../helper_models/auth_session.dart';
import '../helper_models/exceptions/auth_request_exception.dart';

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

  /// Meldet jede Änderung am Konto, beginnend mit dem aktuellen Stand.
  ///
  /// `null`, wenn niemand angemeldet ist.
  Stream<AuthAccount?> watchAccount() {
    return _auth.onAuthStateChange.map((authState) {
      final user = authState.session?.user;
      return user == null ? null : _mapAccount(user);
    });
  }

  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    await _guard(
      () => _auth.signInWithPassword(email: email, password: password),
    );
  }

  /// Registriert einen neuen Benutzer und meldet ihn direkt an.
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String locale,
  }) async {
    final response = await _guard(
      () => _auth.signUp(
        email: email,
        password: password,
        data: {'name': name, 'locale': locale},
      ),
    );
    // Passiert nur, wenn in Supabase „Confirm email“ eingeschaltet ist.
    if (response.session == null) {
      throw const AuthRequestException(AuthErrorType.emailNotConfirmed);
    }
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
  Future<void> signInAnonymously({required String locale}) async {
    await _guard(() => _auth.signInAnonymously(data: {'locale': locale}));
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

  /// Sendet die Bestätigungsmails für eine neue E-Mail-Adresse.
  ///
  /// Bis zur Bestätigung steht sie in [AuthAccount.pendingEmail].
  Future<AuthAccount> updateEmail(String email) async {
    final response = await _guard(
      () => _auth.updateUser(
        UserAttributes(email: email),
        emailRedirectTo: loginRedirectUrl,
      ),
    );
    return _mapAccount(response.user!);
  }

  /// Löscht das Konto mit allen Daten in der Datenbank und meldet den Benutzer
  /// danach ab.
  Future<void> deleteAccount() async {
    await _guard(
      () => Supabase.instance.client.rpc<void>('delete_own_account'),
    );
    await signOut();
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

  AuthAccount _mapAccount(User user) {
    final providers = user.appMetadata['providers'];
    return AuthAccount(
      email: _nullIfEmpty(user.email),
      pendingEmail: _nullIfEmpty(user.newEmail),
      hasEmailLogin: providers is List && providers.contains('email'),
    );
  }

  /// Supabase gibt bei Gästen eine leere E-Mail-Adresse zurück.
  String? _nullIfEmpty(String? text) {
    return text == null || text.isEmpty ? null : text;
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_mapError(error), stackTrace);
    }
  }

  AuthRequestException _mapError(Object error) {
    if (error is AuthRetryableFetchException || error is SocketException) {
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
