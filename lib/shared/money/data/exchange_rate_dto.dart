import 'package:freezed_annotation/freezed_annotation.dart';

part 'exchange_rate_dto.freezed.dart';
part 'exchange_rate_dto.g.dart';

@freezed
class ExchangeRateDto with _$ExchangeRateDto {
  const ExchangeRateDto._();

  const factory ExchangeRateDto({
    required double rate,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _ExchangeRateDto;

  factory ExchangeRateDto.fromJson(Map<String, dynamic> json) =>
      _$ExchangeRateDtoFromJson(json);
}
