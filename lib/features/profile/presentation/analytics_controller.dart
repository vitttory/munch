import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/network/app_exception.dart';
import '../data/analytics_providers.dart';
import '../domain/analytics_repository.dart';
import 'analytics_state.dart';

class AnalyticsController extends StateNotifier<AnalyticsState> {
  AnalyticsController(this._repository) : super(const AnalyticsState.loading()) {
    load();
  }

  final AnalyticsRepository _repository;

  Future<void> load() async {
    state = const AnalyticsState.loading();
    try {
      final data = await _repository.fetchAnalytics();
      state = AnalyticsState.loaded(data);
    } on AppException catch (e) {
      state = AnalyticsState.error(e.message);
    } catch (_) {
      state = const AnalyticsState.error('');
    }
  }

  Future<void> refresh() => load();
}

final analyticsControllerProvider =
    StateNotifierProvider<AnalyticsController, AnalyticsState>((ref) {
  return AnalyticsController(ref.watch(analyticsRepositoryProvider));
});
