import 'dart:async';

import 'package:race_up/data/helper_models/auth_account.dart';
import 'package:race_up/data/helper_models/auth_session.dart';
import 'package:race_up/data/helper_models/exceptions/auth_request_exception.dart';
import 'package:race_up/data/repositories/auth_repository.dart';

/// Ersetzt Supabase in den Tests. Beginnt abgemeldet.
class FakeAuthRepository implements AuthRepository {
  static const String userId = 'user-1';

  /// Wird bei der nächsten Anfrage geworfen.
  AuthErrorType? nextError;

  bool isPasswordResetLink = true;

  /// Konto des Benutzers, sobald er angemeldet ist.
  AuthAccount account = const AuthAccount(
    email: 'lena@example.com',
    hasEmailLogin: true,
  );
  bool isAccountDeleted = false;

  final StreamController<AuthSession> sessions =
      StreamController<AuthSession>.broadcast();

  @override
  String? currentUserId;

  void addSession(AuthSessionStatus status) {
    currentUserId = status == AuthSessionStatus.signedOut ? null : userId;
    sessions.add(AuthSession(status: status, userId: currentUserId));
  }

  Future<void> _respond([AuthSessionStatus? status]) async {
    final error = nextError;
    nextError = null;
    if (error != null) {
      throw AuthRequestException(error);
    }
    if (status != null) {
      addSession(status);
    }
  }

  @override
  Stream<AuthSession> watchSession() async* {
    yield AuthSession(
      status: currentUserId == null
          ? AuthSessionStatus.signedOut
          : AuthSessionStatus.signedIn,
      userId: currentUserId,
    );
    yield* sessions.stream;
  }

  @override
  Stream<AuthAccount?> watchAccount() async* {
    yield currentUserId == null ? null : account;
    yield* sessions.stream.map(
      (session) => session.userId == null ? null : account,
    );
  }

  @override
  Future<AuthAccount> updateEmail(String email) async {
    await _respond();
    return account = AuthAccount(
      email: account.email,
      pendingEmail: email,
      hasEmailLogin: account.hasEmailLogin,
    );
  }

  @override
  Future<void> deleteAccount() async {
    await _respond(AuthSessionStatus.signedOut);
    isAccountDeleted = true;
  }

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) => _respond(AuthSessionStatus.signedIn);

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String locale,
  }) => _respond(AuthSessionStatus.signedIn);

  @override
  Future<void> signInWithGoogle() => _respond();

  @override
  Future<void> signInAnonymously({required String locale}) =>
      _respond(AuthSessionStatus.signedIn);

  @override
  Future<void> sendPasswordResetEmail(String email) => _respond();

  @override
  Future<void> updatePassword(String password) =>
      _respond(AuthSessionStatus.signedIn);

  @override
  Future<void> signOut() => _respond(AuthSessionStatus.signedOut);

  @override
  Future<bool> isLatestLinkPasswordReset() async => isPasswordResetLink;
}
