import 'dart:io';

import '../http_exception.dart';
import 'constant.dart';

class BadRequestException extends HttpException {
  static const int httpErrorCode = HttpStatus.badRequest;

  const BadRequestException({String? response, String? details})
    : super(httpErrorCode, response, details);

  @override
  String toString() => response ?? descriptionOfBadRequestException;
}
