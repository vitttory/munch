import 'dart:io';

import '../http_exception.dart';
import 'constant.dart';

class LockedException extends HttpException {
  static const int httpErrorCode = HttpStatus.locked;

  const LockedException({String? response, String? details})
    : super(httpErrorCode, response, details);

  @override
  String toString() => response ?? descriptionOfLockedException;
}
