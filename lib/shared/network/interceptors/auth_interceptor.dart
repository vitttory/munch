import 'package:dio/dio.dart';

/// Attaches `Authorization: Bearer …` when an access token is available.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._readAccessToken);

  final String? Function() _readAccessToken;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
