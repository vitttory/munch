import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import 'recipe_repository.dart';
import 'recipes_data.dart';

/// `null` = loading; otherwise saved recipes (may be empty).
class SavedRecipesController extends StateNotifier<List<RecipeItem>?> {
  SavedRecipesController(this._repository) : super(null) {
    load();
  }

  final RecipeRepository _repository;

  Future<void> load() async {
    state = await _repository.fetchSavedRecipes();
  }

  Future<RecipeItem> add(RecipeItem recipe) async {
    final saved = await _repository.createSavedRecipe(recipe);
    state = [saved, ...(state ?? [])];
    return saved;
  }

  Future<RecipeItem> update(RecipeItem recipe) async {
    final updated = await _repository.updateSavedRecipe(recipe);
    state = (state ?? []).map((r) => r.id == updated.id ? updated : r).toList();
    return updated;
  }

  Future<void> remove(String recipeId) async {
    await _repository.deleteSavedRecipe(recipeId);
    state = (state ?? []).where((r) => r.id != recipeId).toList();
  }

  bool isSaved(String recipeId) => (state ?? []).any((r) => r.id == recipeId);
}

final savedRecipesProvider =
    StateNotifierProvider<SavedRecipesController, List<RecipeItem>?>(
  (ref) => SavedRecipesController(ref.watch(recipeRepositoryProvider)),
);
