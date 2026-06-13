import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';
import '../../data/recipes_data.dart';
import '../../domain/recipe_source.dart';

part 'create_saved_recipe_request_dto.freezed.dart';
part 'create_saved_recipe_request_dto.g.dart';

@freezed
class CreateSavedRecipeRequestDto
    with _$CreateSavedRecipeRequestDto
    implements Serializable {
  const factory CreateSavedRecipeRequestDto({
    required String title,
    @JsonKey(name: 'prep_time') required String prepTime,
    @JsonKey(name: 'ingredient_badges') required List<String> ingredientBadges,
    @JsonKey(name: 'money_saved') required double moneySaved,
    @JsonKey(name: 'color_value') required int colorValue,
    required String complexity,
    @JsonKey(name: 'icon_name') required String iconName,
    required List<String> steps,
    required String source,
  }) = _CreateSavedRecipeRequestDto;

  factory CreateSavedRecipeRequestDto.fromJson(Map<String, dynamic> json) =>
      _$CreateSavedRecipeRequestDtoFromJson(json);

  factory CreateSavedRecipeRequestDto.fromRecipe(RecipeItem recipe) =>
      CreateSavedRecipeRequestDto(
        title: recipe.title,
        prepTime: recipe.prepTime,
        ingredientBadges: recipe.ingredientBadges,
        moneySaved: recipe.moneySaved,
        colorValue: recipe.colorValue,
        complexity: normalizeRecipeComplexity(recipe.complexity),
        iconName: recipe.iconName,
        steps: recipe.steps,
        source: recipe.source == RecipeSource.manual ? 'manual' : 'ai',
      );
}
