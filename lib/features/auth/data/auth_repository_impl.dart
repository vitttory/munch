import '../../../shared/network/app_exception.dart';
import '../../../shared/network/http_data_source.dart';
import '../domain/auth_canceled_exception.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_session.dart';
import '../domain/ports/auth_token_storage.dart';
import '../domain/ports/google_sign_in_service.dart';
import 'dtos/auth_google_request_dto.dart';
import 'dtos/auth_response_dto.dart';
import 'rest/constants.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._publicApi,
    this._privateApi,
    this._googleSignIn,
    this._tokenStorage,
  );

  final HttpDataSource _publicApi;
  final HttpDataSource _privateApi;
  final GoogleSignInService _googleSignIn;
  final AuthTokenStorage _tokenStorage;

  @override
  Future<AuthSession> signInWithGoogle() async {
    try {
      final idToken = await _googleSignIn.signInAndGetIdToken();
      final response = await _publicApi.post<AuthResponseDto>(
        pathAuthGoogle,
        body: AuthGoogleRequestDto(idToken: idToken),
        deserializer: AuthResponseDto.fromJson,
      );
      final session = AuthSession(
        accessToken: response.accessToken,
        user: response.user.toDomain(),
      );
      await _tokenStorage.save(session);
      return session;
    } on AuthCanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<AuthSession?> restoreSession() async {
    try {
      return await _tokenStorage.read();
    } catch (_) {
      await _tokenStorage.clear();
      return null;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Local session must clear even if Google sign-out fails.
    }
    await _tokenStorage.clear();
  }

  @override
  Future<void> deleteAccount() async {
    try {
      await _privateApi.delete<void>(pathUser);
    } catch (e) {
      throw AppException.from(e);
    } finally {
      try {
        await _googleSignIn.signOut();
      } catch (_) {}
      await _tokenStorage.clear();
    }
  }
}
