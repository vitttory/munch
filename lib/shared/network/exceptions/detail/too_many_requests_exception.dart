import 'dart:io';

import '../http_exception.dart';
import 'constant.dart';

class TooManyRequestsException extends HttpException {
  static const int httpErrorCode = HttpStatus.tooManyRequests;

  const TooManyRequestsException({String? response, String? details})
    : super(httpErrorCode, response, details);

  @override
  String toString() => response ?? descriptionOfTooManyRequestsException;
}
