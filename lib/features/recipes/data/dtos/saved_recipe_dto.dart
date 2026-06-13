import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/recipes_data.dart';
import '../../domain/recipe_source.dart';

part 'saved_recipe_dto.freezed.dart';
part 'saved_recipe_dto.g.dart';

@freezed
class SavedRecipeDto with _$SavedRecipeDto {
  const SavedRecipeDto._();

  const factory SavedRecipeDto({
    required String id,
    required String title,
    @JsonKey(name: 'prep_time') required String prepTime,
    @JsonKey(name: 'ingredient_badges') required List<String> ingredientBadges,
    @JsonKey(name: 'money_saved') required double moneySaved,
    @JsonKey(name: 'color_value') required int colorValue,
    required String complexity,
    @JsonKey(name: 'icon_name') required String iconName,
    required List<String> steps,
    required String source,
  }) = _SavedRecipeDto;

  factory SavedRecipeDto.fromJson(Map<String, dynamic> json) =>
      _$SavedRecipeDtoFromJson(json);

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
        source: source == 'manual' ? RecipeSource.manual : RecipeSource.ai,
      );
}
