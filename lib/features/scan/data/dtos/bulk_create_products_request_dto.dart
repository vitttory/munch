import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../inventory/data/dtos/create_product_request_dto.dart';
import '../../../../shared/network/serializable.dart';
import '../../../inventory/data/dtos/products_response_dto.dart';

part 'bulk_create_products_request_dto.freezed.dart';
part 'bulk_create_products_request_dto.g.dart';

@freezed
class BulkCreateProductsRequestDto
    with _$BulkCreateProductsRequestDto
    implements Serializable {
  const factory BulkCreateProductsRequestDto({
    required List<CreateProductRequestDto> products,
  }) = _BulkCreateProductsRequestDto;

  factory BulkCreateProductsRequestDto.fromJson(Map<String, dynamic> json) =>
      _$BulkCreateProductsRequestDtoFromJson(json);
}

typedef BulkCreateProductsResponseDto = ProductsResponseDto;
