import 'package:google_sign_in/google_sign_in.dart';

import '../domain/auth_canceled_exception.dart';
import '../domain/ports/google_sign_in_service.dart';

class GoogleSignInServiceImpl implements GoogleSignInService {
  GoogleSignInServiceImpl(this._googleSignIn);

  final GoogleSignIn _googleSignIn;
  bool _initialized = false;

  @override
  Future<void> ensureInitialized() async {
    if (_initialized) return;
    await _googleSignIn.initialize();
    _initialized = true;
  }

  @override
  Future<String> signInAndGetIdToken() async {
    await ensureInitialized();
    try {
      final account = await _googleSignIn.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw Exception('Google did not return an ID token.');
      }
      return idToken;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthCanceledException();
      }
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    await ensureInitialized();
    await _googleSignIn.signOut();
  }
}
