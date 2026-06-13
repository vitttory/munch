import 'dart:io';

import '../http_exception.dart';
import 'constant.dart';

class InternalServerErrorException extends HttpException {
  static const int httpErrorCode = HttpStatus.internalServerError;

  const InternalServerErrorException({String? response, String? details})
    : super(httpErrorCode, response, details);

  @override
  String toString() => response ?? descriptionOfInternalServerErrorException;
}
