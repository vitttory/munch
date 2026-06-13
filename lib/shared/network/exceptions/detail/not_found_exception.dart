import 'dart:io';

import '../http_exception.dart';
import 'constant.dart';

class NotFoundException extends HttpException {
  static const int httpErrorCode = HttpStatus.notFound;

  const NotFoundException({String? response, String? details})
    : super(httpErrorCode, response, details);

  @override
  String toString() => response ?? descriptionOfNotFoundException;
}
