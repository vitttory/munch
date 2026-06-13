/// User dismissed the Google sign-in flow.
class AuthCanceledException implements Exception {
  const AuthCanceledException();

  @override
  String toString() => 'Sign-in was canceled.';
}
