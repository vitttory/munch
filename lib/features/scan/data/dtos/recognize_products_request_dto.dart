import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';

part 'recognize_products_request_dto.freezed.dart';
part 'recognize_products_request_dto.g.dart';

@freezed
class RecognizeProductsRequestDto
    with _$RecognizeProductsRequestDto
    implements Serializable {
  const factory RecognizeProductsRequestDto({
    @JsonKey(name: 'image_base64') required String imageBase64,
    @JsonKey(name: 'image_mime_type') required String imageMimeType,
    required String mode,
    String? locale,
    String? currency,
  }) = _RecognizeProductsRequestDto;

  factory RecognizeProductsRequestDto.fromJson(Map<String, dynamic> json) =>
      _$RecognizeProductsRequestDtoFromJson(json);
}
