import 'package:freezed_annotation/freezed_annotation.dart';

import '../recipes_data.dart';
import 'generated_recipe_dto.dart';

part 'generate_recipes_response_dto.freezed.dart';
part 'generate_recipes_response_dto.g.dart';

@freezed
class GenerateRecipesResponseDto with _$GenerateRecipesResponseDto {
  const GenerateRecipesResponseDto._();

  const factory GenerateRecipesResponseDto({
    required List<GeneratedRecipeDto> recipes,
  }) = _GenerateRecipesResponseDto;

  factory GenerateRecipesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$GenerateRecipesResponseDtoFromJson(json);

  List<RecipeItem> toDomain() =>
      recipes.map((recipe) => recipe.toDomain()).toList();
}
