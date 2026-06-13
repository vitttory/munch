import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api_config.dart';
import '../dio_factory.dart';
import '../http_data_source.dart';
import '../interceptors/log_interceptor.dart';
import '../rest/http_data_source_adapter.dart';

HttpDataSource _createHttpDataSource(List<Interceptor> interceptors) {
  final client = createDio(ApiConfig.baseUrl)..interceptors.addAll(interceptors);
  return HttpDataSourceAdapter(client);
}

/// Unauthenticated Munch API (e.g. `POST /v1/auth/google`, health checks).
final publicApiProvider = Provider<HttpDataSource>((ref) {
  final interceptors = <Interceptor>[
    if (kDebugMode) DebugLogInterceptor(),
  ];
  return _createHttpDataSource(interceptors);
});
