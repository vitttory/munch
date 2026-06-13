import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/network/network.dart';
import '../domain/shopping_list_repository.dart';
import 'shopping_list_repository_impl.dart';

final shoppingListRepositoryProvider = Provider<ShoppingListRepository>((ref) {
  return ShoppingListRepositoryImpl(ref.watch(privateApiProvider));
});
