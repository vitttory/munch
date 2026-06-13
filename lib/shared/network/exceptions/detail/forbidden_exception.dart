import 'dart:io';

import '../http_exception.dart';
import 'constant.dart';

class ForbiddenException extends HttpException {
  static const int httpErrorCode = HttpStatus.forbidden;

  const ForbiddenException({String? response, String? details})
    : super(httpErrorCode, response, details);

  @override
  String toString() => response ?? descriptionOfForbiddenException;
}
