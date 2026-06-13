import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';
import 'product_expiry_date_json.dart';

part 'patch_product_request_dto.freezed.dart';
part 'patch_product_request_dto.g.dart';

@freezed
class PatchProductRequestDto
    with _$PatchProductRequestDto
    implements Serializable {
  const factory PatchProductRequestDto({
    String? name,
    String? category,
    @JsonKey(
      name: 'expiry_date',
      fromJson: productExpiryDateFromJsonNullable,
      toJson: productExpiryDateToJsonNullable,
    )
    DateTime? expiryDate,
    double? price,
    double? quantity,
    @JsonKey(name: 'quantity_unit') String? quantityUnit,
    @JsonKey(name: 'amount_per_unit') double? amountPerUnit,
    @JsonKey(name: 'amount_per_unit_unit') String? amountPerUnitUnit,
    @JsonKey(name: 'unit_label') String? unitLabel,
    @JsonKey(name: 'is_opened') bool? isOpened,
  }) = _PatchProductRequestDto;

  factory PatchProductRequestDto.fromJson(Map<String, dynamic> json) =>
      _$PatchProductRequestDtoFromJson(json);
}
