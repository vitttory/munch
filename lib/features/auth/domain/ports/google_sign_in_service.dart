/// Google Sign-In → Google ID token for the Munch API.
abstract class GoogleSignInService {
  Future<void> ensureInitialized();

  Future<String> signInAndGetIdToken();

  Future<void> signOut();
}
