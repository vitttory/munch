import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/product.dart';
import 'product_dto.dart';

part 'product_action_response_dto.freezed.dart';
part 'product_action_response_dto.g.dart';

@freezed
class ProductActionResponseDto with _$ProductActionResponseDto {
  const ProductActionResponseDto._();

  const factory ProductActionResponseDto({
    ProductDto? product,
    @Default(false) bool deleted,
  }) = _ProductActionResponseDto;

  factory ProductActionResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ProductActionResponseDtoFromJson(json);

  ({Product? product, bool deleted}) toDomain() {
    return (
      product: product?.toDomain(),
      deleted: deleted,
    );
  }
}
