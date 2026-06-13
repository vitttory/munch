import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/network/network.dart';
import '../domain/analytics_repository.dart';
import 'analytics_repository_impl.dart';

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepositoryImpl(ref.watch(privateApiProvider));
});
