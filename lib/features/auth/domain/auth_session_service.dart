import 'auth_session.dart';

/// Auth session lifecycle.
abstract class AuthSessionService {
  /// Hot stream of the current profile / session (`null` when signed out).
  Stream<AuthSession?> observeProfile();

  Future<void> restoreProfile();

  Future<AuthSession> signInWithGoogle();

  Future<void> signOut();

  Future<void> deleteAccount();
}
