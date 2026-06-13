import 'dart:io';

import '../http_exception.dart';
import 'constant.dart';

class UpgradeRequiredException extends HttpException {
  static const int httpErrorCode = HttpStatus.upgradeRequired;

  const UpgradeRequiredException({String? response, String? details})
    : super(httpErrorCode, response, details);

  @override
  String toString() => response ?? descriptionOfUpgradeRequiredException;
}
