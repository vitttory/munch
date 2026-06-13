import 'package:dio/dio.dart';

import 'constants.dart';

/// Creates a configured [Dio] client for the Munch API.
Dio createDio(
  String baseUrl, {
  ResponseType? responseType,
}) {
  return Dio(
    BaseOptions(
      baseUrl: baseUrl,
      responseType: responseType,
      connectTimeout: HttpTimeouts.defaultTimeout,
      receiveTimeout: HttpTimeouts.defaultTimeout,
      sendTimeout: HttpTimeouts.defaultTimeout,
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );
}
