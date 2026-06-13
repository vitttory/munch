import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../domain/shopping_list.dart';
import 'shopping_lists_controller.dart';

export 'shopping_lists_controller.dart';

final shoppingListsControllerProvider =
    StateNotifierProvider<ShoppingListsController, List<ShoppingList>?>(
      (ref) =>
          ShoppingListsController(ref.watch(shoppingListRepositoryProvider)),
    );
