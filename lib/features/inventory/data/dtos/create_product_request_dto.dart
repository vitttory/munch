import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';
import 'product_expiry_date_json.dart';

part 'create_product_request_dto.freezed.dart';
part 'create_product_request_dto.g.dart';

@freezed
class CreateProductRequestDto
    with _$CreateProductRequestDto
    implements Serializable {
  const factory CreateProductRequestDto({
    required String name,
    required String category,
    @JsonKey(
      name: 'expiry_date',
      fromJson: productExpiryDateFromJson,
      toJson: productExpiryDateToJson,
    )
    required DateTime expiryDate,
    required double price,
    @Default(1) double quantity,
    @JsonKey(name: 'quantity_unit') @Default('pcs') String quantityUnit,
    @JsonKey(name: 'amount_per_unit') double? amountPerUnit,
    @JsonKey(name: 'amount_per_unit_unit') String? amountPerUnitUnit,
    @JsonKey(name: 'unit_label') String? unitLabel,
  }) = _CreateProductRequestDto;

  factory CreateProductRequestDto.fromJson(Map<String, dynamic> json) =>
      _$CreateProductRequestDtoFromJson(json);
}
