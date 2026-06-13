import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/recipes_data.dart';
import '../../domain/recipe_source.dart';

part 'generated_recipe_dto.freezed.dart';
part 'generated_recipe_dto.g.dart';

@freezed
class GeneratedRecipeDto with _$GeneratedRecipeDto {
  const GeneratedRecipeDto._();

  const factory GeneratedRecipeDto({
    required String id,
    required String title,
    @JsonKey(name: 'prep_time') required String prepTime,
    @JsonKey(name: 'ingredient_badges') required List<String> ingredientBadges,
    @JsonKey(name: 'money_saved') required double moneySaved,
    @JsonKey(name: 'color_value') required int colorValue,
    required String complexity,
    @JsonKey(name: 'icon_name') required String iconName,
    required List<String> steps,
  }) = _GeneratedRecipeDto;

  factory GeneratedRecipeDto.fromJson(Map<String, dynamic> json) =>
      _$GeneratedRecipeDtoFromJson(json);

  RecipeItem toDomain() => RecipeItem(
        id: id,
        title: title,
        prepTime: prepTime,
        ingredientBadges: ingredientBadges,
        moneySaved: moneySaved,
        colorValue: colorValue,
        complexity: complexity,
        iconName: iconName,
        steps: steps,
        source: RecipeSource.ai,
      );
}
