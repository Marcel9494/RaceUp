import 'dart:async';

import 'package:race_up/data/models/auth_request_exception.dart';
import 'package:race_up/data/models/auth_session.dart';
import 'package:race_up/data/repositories/auth_repository.dart';

/// Ersetzt Supabase in den Tests. Beginnt abgemeldet.
class FakeAuthRepository implements AuthRepository {
  static const String userId = 'user-1';

  /// Wird bei der nächsten Anfrage geworfen.
  AuthErrorType? nextError;

  /// Ob nach der Registrierung zuerst die E-Mail bestätigt werden muss.
  bool isConfirmationRequired = false;
  bool isPasswordResetLink = true;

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
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) => _respond(AuthSessionStatus.signedIn);

  @override
  Future<bool> signUp({
    required String firstName,
    required String email,
    required String password,
    String? countryCode,
  }) async {
    await _respond(isConfirmationRequired ? null : AuthSessionStatus.signedIn);
    return !isConfirmationRequired;
  }

  @override
  Future<void> resendConfirmationEmail(String email) => _respond();

  @override
  Future<void> signInWithGoogle() => _respond();

  @override
  Future<void> signInAnonymously({String? countryCode}) =>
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
