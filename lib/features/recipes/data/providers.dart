import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/network/network.dart';
import 'recipe_repository.dart';
import 'recipe_repository_impl.dart';

final recipeRepositoryProvider = Provider<RecipeRepository>((ref) {
  return RecipeRepositoryImpl(ref.watch(privateApiProvider));
});
