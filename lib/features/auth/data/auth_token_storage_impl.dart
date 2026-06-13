import '../../../shared/storage/object_storage.dart';

import '../domain/auth_session.dart';
import '../domain/ports/auth_token_storage.dart';

class AuthTokenStorageImpl implements AuthTokenStorage {
  AuthTokenStorageImpl(this._storage);

  final ObjectStorage _storage;

  static const _sessionKey = 'munch_auth_session';

  @override
  Future<void> save(AuthSession session) =>
      _storage.put(_sessionKey, session.toJson());

  @override
  Future<AuthSession?> read() async {
    if (!await _storage.contains(_sessionKey)) {
      return null;
    }
    final json = await _storage.get<Map<String, dynamic>>(_sessionKey);
    return AuthSession.fromJson(json);
  }

  @override
  Future<void> clear() => _storage.remove(_sessionKey);
}
