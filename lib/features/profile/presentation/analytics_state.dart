import '../domain/analytics.dart';

class AnalyticsState {
  const AnalyticsState({
    required this.isLoading,
    this.error,
    this.data,
  });

  final bool isLoading;
  final String? error;
  final UserAnalytics? data;

  const AnalyticsState.loading()
      : isLoading = true,
        error = null,
        data = null;

  const AnalyticsState.loaded(UserAnalytics analytics)
      : isLoading = false,
        error = null,
        data = analytics;

  const AnalyticsState.error(String message)
      : isLoading = false,
        error = message,
        data = null;
}
