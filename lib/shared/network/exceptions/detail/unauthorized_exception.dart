import 'dart:io';

import '../http_exception.dart';
import 'constant.dart';

class UnauthorizedException extends HttpException {
  static const int httpErrorCode = HttpStatus.unauthorized;

  const UnauthorizedException({String? response, String? details})
    : super(httpErrorCode, response, details);

  @override
  String toString() => response ?? descriptionOfUnauthorizedException;
}
