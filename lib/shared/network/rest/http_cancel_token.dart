import 'package:dio/dio.dart';

import '../cancelable.dart';

/// Encapsulates logic to cancel an HTTP request.
class HttpCancelToken extends CancelToken implements Cancelable {
  HttpCancelToken();
}
