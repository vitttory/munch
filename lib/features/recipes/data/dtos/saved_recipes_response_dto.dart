import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';
import 'saved_recipe_dto.dart';

part 'saved_recipes_response_dto.freezed.dart';
part 'saved_recipes_response_dto.g.dart';

@freezed
class SavedRecipesResponseDto
    with _$SavedRecipesResponseDto
    implements Serializable {
  const SavedRecipesResponseDto._();

  const factory SavedRecipesResponseDto({
    required List<SavedRecipeDto> recipes,
  }) = _SavedRecipesResponseDto;

  factory SavedRecipesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$SavedRecipesResponseDtoFromJson(json);

  List<SavedRecipeDto> get items => recipes;
}
