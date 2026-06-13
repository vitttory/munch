import 'recipes_data.dart';

abstract class RecipeRepository {
  Future<List<RecipeItem>> fetchSavedRecipes();

  Future<RecipeItem> createSavedRecipe(RecipeItem recipe);

  Future<RecipeItem> updateSavedRecipe(RecipeItem recipe);

  Future<void> deleteSavedRecipe(String recipeId);

  Future<List<RecipeItem>> generateFromPantry({
    required String locale,
    int count,
    bool considerAllergens,
  });
}
