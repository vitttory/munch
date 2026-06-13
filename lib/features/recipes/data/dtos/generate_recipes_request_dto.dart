import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';

part 'generate_recipes_request_dto.freezed.dart';
part 'generate_recipes_request_dto.g.dart';

@freezed
class GenerateRecipesRequestDto
    with _$GenerateRecipesRequestDto
    implements Serializable {
  const factory GenerateRecipesRequestDto({
    required String locale,
    @Default(5) int count,
    @JsonKey(name: 'consider_allergens') @Default(true) bool considerAllergens,
  }) = _GenerateRecipesRequestDto;

  factory GenerateRecipesRequestDto.fromJson(Map<String, dynamic> json) =>
      _$GenerateRecipesRequestDtoFromJson(json);
}
