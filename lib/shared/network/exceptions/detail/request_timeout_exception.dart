import 'dart:io';

import '../http_exception.dart';
import 'constant.dart';

class RequestTimeoutException extends HttpException {
  static const int httpErrorCode = HttpStatus.requestTimeout;

  const RequestTimeoutException({String? response, String? details})
    : super(httpErrorCode, response, details);

  @override
  String toString() => response ?? descriptionOfRequestTimeoutException;
}
