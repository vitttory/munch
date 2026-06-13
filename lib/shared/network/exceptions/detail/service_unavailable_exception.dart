import 'dart:io';

import '../http_exception.dart';
import 'constant.dart';

class ServiceUnavailableException extends HttpException {
  static const int httpErrorCode = HttpStatus.serviceUnavailable;

  const ServiceUnavailableException({String? response, String? details})
    : super(httpErrorCode, response, details);

  @override
  String toString() => response ?? descriptionOfServiceUnavailableException;
}
