import 'dart:io';

import '../http_exception.dart';
import 'constant.dart';

class GoneException extends HttpException {
  static const int httpErrorCode = HttpStatus.gone;

  const GoneException({String? response, String? details})
    : super(httpErrorCode, response, details);

  @override
  String toString() => response ?? descriptionOfGoneException;
}
