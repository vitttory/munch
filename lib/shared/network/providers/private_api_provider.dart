import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/auth/data/auth_session_providers.dart';
import '../api_config.dart';
import '../dio_factory.dart';
import '../http_data_source.dart';
import '../interceptors/auth_interceptor.dart';
import '../interceptors/log_interceptor.dart';
import '../rest/http_data_source_adapter.dart';

/// Authenticated Munch API (`Authorization: Bearer` JWT).
final privateApiProvider = Provider<HttpDataSource>((ref) {
  final interceptors = <Interceptor>[
    if (kDebugMode) DebugLogInterceptor(),
    AuthInterceptor(
      () => ref.read(authProfileBusProvider).valueOrNull?.accessToken,
    ),
  ];
  final client = createDio(ApiConfig.baseUrl)..interceptors.addAll(interceptors);
  return HttpDataSourceAdapter(client);
});
