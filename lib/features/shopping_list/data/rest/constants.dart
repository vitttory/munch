/// Authenticated shopping list API (see backend `router.go`).
const pathShoppingLists = '/v1/user/shopping-lists';

String pathShoppingList(String listId) => '$pathShoppingLists/$listId';

String pathShoppingListItems(String listId) =>
    '${pathShoppingList(listId)}/items';

String pathShoppingListItem(String listId, String itemId) =>
    '${pathShoppingListItems(listId)}/$itemId';
