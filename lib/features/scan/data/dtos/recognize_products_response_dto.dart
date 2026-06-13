import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';
import 'recognized_product_dto.dart';

part 'recognize_products_response_dto.freezed.dart';
part 'recognize_products_response_dto.g.dart';

@freezed
class RecognizeProductsResponseDto
    with _$RecognizeProductsResponseDto
    implements Serializable {
  const factory RecognizeProductsResponseDto({
    required List<RecognizedProductDto> items,
  }) = _RecognizeProductsResponseDto;

  factory RecognizeProductsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$RecognizeProductsResponseDtoFromJson(json);
}
