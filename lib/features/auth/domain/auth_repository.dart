import 'auth_session.dart';

/// Auth operations against Munch API and Google Sign-In.
abstract class AuthRepository {
  Future<AuthSession> signInWithGoogle();

  Future<AuthSession?> restoreSession();

  Future<void> signOut();

  Future<void> deleteAccount();
}
