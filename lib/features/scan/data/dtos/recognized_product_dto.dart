import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../inventory/data/dtos/product_expiry_date_json.dart';
import '../../domain/recognized_product.dart';

part 'recognized_product_dto.freezed.dart';
part 'recognized_product_dto.g.dart';

@freezed
class RecognizedProductDto with _$RecognizedProductDto {
  const factory RecognizedProductDto({
    required String name,
    required String category,
    @JsonKey(name: 'expiry_date', fromJson: _expiryFromJson, toJson: _expiryToJson)
    DateTime? expiryDate,
    double? price,
    @Default(0.75) double confidence,
    @Default(1) double quantity,
  }) = _RecognizedProductDto;

  factory RecognizedProductDto.fromJson(Map<String, dynamic> json) =>
      _$RecognizedProductDtoFromJson(json);
}

DateTime? _expiryFromJson(Object? value) {
  if (value == null) return null;
  if (value is String && value.trim().isEmpty) return null;
  return productExpiryDateFromJson(value);
}

Object? _expiryToJson(DateTime? value) =>
    value == null ? null : productExpiryDateToJson(value);

extension RecognizedProductDtoX on RecognizedProductDto {
  RecognizedProduct toDomain() => RecognizedProduct(
        name: name,
        category: category,
        quantity: quantity <= 0 ? 1 : quantity,
        expiryDate: expiryDate,
        price: price,
        confidence: confidence,
      );
}
