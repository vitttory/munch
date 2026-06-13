import '../auth_session.dart';

/// Persists the active [AuthSession] locally.
abstract class AuthTokenStorage {
  Future<void> save(AuthSession session);

  Future<AuthSession?> read();

  Future<void> clear();
}
