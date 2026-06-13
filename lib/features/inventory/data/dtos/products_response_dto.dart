import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/product.dart';
import 'product_dto.dart';

part 'products_response_dto.freezed.dart';
part 'products_response_dto.g.dart';

@freezed
class ProductsResponseDto with _$ProductsResponseDto {
  const ProductsResponseDto._();

  const factory ProductsResponseDto({
    required List<ProductDto> products,
  }) = _ProductsResponseDto;

  factory ProductsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ProductsResponseDtoFromJson(json);

  List<Product> toDomain() => products.map((p) => p.toDomain()).toList();
}
