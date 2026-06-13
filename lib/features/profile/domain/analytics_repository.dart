import '../domain/analytics.dart';

abstract class AnalyticsRepository {
  Future<UserAnalytics> fetchAnalytics();
}
