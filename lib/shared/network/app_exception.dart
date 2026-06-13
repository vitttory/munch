import 'package:dio/dio.dart';

import 'exceptions/index.dart';

/// Human-readable error for UI layers (notifiers / screens).
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  factory AppException.from(Object error) {
    return AppException(messageFrom(error));
  }

  @override
  String toString() => message;
}

/// Maps network-layer errors to a user-visible string.
String messageFrom(Object error) {
  if (error is HttpException) {
    return error.response ?? error.toString();
  }
  if (error is CanceledException) {
    return error.toString();
  }
  if (error is MalformedResponseException) {
    return error.toString();
  }
  if (error is RequestTimeoutException) {
    return error.toString();
  }
  if (error is DioException) {
    return switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout =>
        'Could not reach the server. Check your connection.',
      _ => 'Something went wrong. Please try again.',
    };
  }
  return 'Something went wrong. Please try again.';
}
