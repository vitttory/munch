import '../../../shared/network/app_exception.dart';
import '../../../shared/network/exceptions/canceled_exception.dart';
import '../../../shared/network/http_data_source.dart';
import '../domain/analytics.dart';
import '../domain/analytics_repository.dart';
import 'dtos/analytics_dto.dart';
import 'rest/analytics_constants.dart';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  AnalyticsRepositoryImpl(this._api);

  final HttpDataSource _api;

  @override
  Future<UserAnalytics> fetchAnalytics() async {
    try {
      final response = await _api.get<AnalyticsDto>(
        pathUserAnalytics,
        deserializer: AnalyticsDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
