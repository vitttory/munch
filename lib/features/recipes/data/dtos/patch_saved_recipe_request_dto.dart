import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';

part 'patch_saved_recipe_request_dto.freezed.dart';
part 'patch_saved_recipe_request_dto.g.dart';

@freezed
class PatchSavedRecipeRequestDto
    with _$PatchSavedRecipeRequestDto
    implements Serializable {
  const factory PatchSavedRecipeRequestDto({
    String? title,
    @JsonKey(name: 'prep_time') String? prepTime,
    @JsonKey(name: 'ingredient_badges') List<String>? ingredientBadges,
    @JsonKey(name: 'money_saved') double? moneySaved,
    @JsonKey(name: 'color_value') int? colorValue,
    String? complexity,
    @JsonKey(name: 'icon_name') String? iconName,
    List<String>? steps,
  }) = _PatchSavedRecipeRequestDto;

  factory PatchSavedRecipeRequestDto.fromJson(Map<String, dynamic> json) =>
      _$PatchSavedRecipeRequestDtoFromJson(json);
}
