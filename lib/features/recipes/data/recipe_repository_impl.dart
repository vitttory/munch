import '../../../shared/network/app_exception.dart';
import '../../../shared/network/constants.dart';
import '../../../shared/network/exceptions/canceled_exception.dart';
import '../../../shared/network/http_data_source.dart';
import 'recipe_repository.dart';
import 'dtos/create_saved_recipe_request_dto.dart';
import 'dtos/generate_recipes_request_dto.dart';
import 'dtos/generate_recipes_response_dto.dart';
import 'dtos/patch_saved_recipe_request_dto.dart';
import 'dtos/saved_recipe_dto.dart';
import 'dtos/saved_recipes_response_dto.dart';
import 'recipes_data.dart';
import 'rest/constants.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  RecipeRepositoryImpl(this._api);

  final HttpDataSource _api;

  @override
  Future<List<RecipeItem>> fetchSavedRecipes() async {
    try {
      final response = await _api.get<SavedRecipesResponseDto>(
        pathRecipes,
        deserializer: SavedRecipesResponseDto.fromJson,
      );
      return response.recipes.map((dto) => dto.toDomain()).toList();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<RecipeItem> createSavedRecipe(RecipeItem recipe) async {
    try {
      final response = await _api.post<SavedRecipeDto>(
        pathRecipes,
        body: CreateSavedRecipeRequestDto.fromRecipe(recipe),
        deserializer: SavedRecipeDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<RecipeItem> updateSavedRecipe(RecipeItem recipe) async {
    try {
      final response = await _api.patch<SavedRecipeDto>(
        pathRecipe(recipe.id),
        body: PatchSavedRecipeRequestDto(
          title: recipe.title,
          prepTime: recipe.prepTime,
          ingredientBadges: recipe.ingredientBadges,
          moneySaved: recipe.moneySaved,
          colorValue: recipe.colorValue,
          complexity: normalizeRecipeComplexity(recipe.complexity),
          iconName: recipe.iconName,
          steps: recipe.steps,
        ),
        deserializer: SavedRecipeDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> deleteSavedRecipe(String recipeId) async {
    try {
      await _api.delete<void>(pathRecipe(recipeId));
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<List<RecipeItem>> generateFromPantry({
    required String locale,
    int count = 5,
    bool considerAllergens = true,
  }) async {
    try {
      final response = await _api.post<GenerateRecipesResponseDto>(
        pathRecipesGenerate,
        body: GenerateRecipesRequestDto(
          locale: locale,
          count: count,
          considerAllergens: considerAllergens,
        ),
        deserializer: GenerateRecipesResponseDto.fromJson,
        timeout: HttpTimeouts.aiTimeout,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
