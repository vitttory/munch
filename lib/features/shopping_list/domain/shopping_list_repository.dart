import 'shopping_list.dart';

abstract class ShoppingListRepository {
  Future<List<ShoppingList>> fetchLists();

  Future<ShoppingList> createList(String name);

  Future<ShoppingList> renameList({
    required String listId,
    required String name,
  });

  Future<void> deleteList(String listId);

  Future<ShoppingList> addItem({
    required String listId,
    required String name,
  });

  Future<ShoppingList> renameItem({
    required String listId,
    required String itemId,
    required String name,
  });

  Future<ShoppingList> setItemChecked({
    required String listId,
    required String itemId,
    required bool isChecked,
  });

  Future<ShoppingList> removeItem({
    required String listId,
    required String itemId,
  });
}
