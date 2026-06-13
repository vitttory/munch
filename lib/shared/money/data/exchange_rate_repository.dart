import '../../../shared/network/http_data_source.dart';
import 'exchange_rate_dto.dart';

const pathFxUsdUah = '/v1/fx/usd-uah';

class ExchangeRateRepository {
  ExchangeRateRepository(this._api);

  final HttpDataSource _api;

  Future<ExchangeRateDto> fetchUsdUah() async {
    return _api.get<ExchangeRateDto>(
      pathFxUsdUah,
      deserializer: ExchangeRateDto.fromJson,
    );
  }
}
