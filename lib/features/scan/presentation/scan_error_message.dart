import 'package:dio/dio.dart';

import '../../../generated/locale_keys.g.dart';
import '../../../shared/network/exceptions/http_exception.dart';

/// Maps scan failures to a [LocaleKeys.scan_*] string for `.tr()`.
String scanErrorMessageKey(Object error) {
  if (error is HttpException) {
    final code = error.statusCode;
    final msg = (error.response ?? '').toLowerCase();
    if (code == 503 || msg.contains('not configured')) {
      return LocaleKeys.scan_errorUnavailable;
    }
    if (code == 502 || msg.contains('could not analyze')) {
      return LocaleKeys.scan_errorFailed;
    }
    if (msg.contains('no products') || msg.contains('no food')) {
      return LocaleKeys.scan_errorNoProducts;
    }
  }
  if (error is DioException) {
    return switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        LocaleKeys.scan_errorConnection,
      _ => LocaleKeys.scan_errorGeneric,
    };
  }
  return LocaleKeys.scan_errorGeneric;
}
