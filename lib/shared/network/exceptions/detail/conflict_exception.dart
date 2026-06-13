import 'dart:io';

import '../http_exception.dart';
import 'constant.dart';

class ConflictException extends HttpException {
  static const int httpErrorCode = HttpStatus.conflict;

  const ConflictException({String? response, String? details})
    : super(httpErrorCode, response, details);

  @override
  String toString() => response ?? descriptionOfConflictException;
}
