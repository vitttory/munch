import 'package:rxdart/rxdart.dart';

import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';
import '../domain/auth_session_service.dart';

class AuthSessionServiceImpl implements AuthSessionService {
  AuthSessionServiceImpl(this._repository, this._profileBus);

  final AuthRepository _repository;
  final BehaviorSubject<AuthSession?> _profileBus;

  @override
  Stream<AuthSession?> observeProfile() => _profileBus.stream.distinct();

  @override
  Future<void> restoreProfile() async {
    final session = await _repository.restoreSession();
    _profileBus.add(session);
  }

  @override
  Future<AuthSession> signInWithGoogle() async {
    final session = await _repository.signInWithGoogle();
    _profileBus.add(session);
    return session;
  }

  @override
  Future<void> signOut() async {
    await _repository.signOut();
    _profileBus.add(null);
  }

  @override
  Future<void> deleteAccount() async {
    await _repository.deleteAccount();
    _profileBus.add(null);
  }
}
