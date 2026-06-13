import '../../../shared/network/app_exception.dart';
import '../../../shared/network/exceptions/canceled_exception.dart';
import '../../../shared/network/http_data_source.dart';
import '../domain/shopping_list.dart';
import '../domain/shopping_list_repository.dart';
import 'dtos/create_shopping_list_item_request_dto.dart';
import 'dtos/create_shopping_list_request_dto.dart';
import 'dtos/patch_shopping_list_item_request_dto.dart';
import 'dtos/patch_shopping_list_request_dto.dart';
import 'dtos/shopping_list_dto.dart';
import 'dtos/shopping_lists_response_dto.dart';
import 'rest/constants.dart';

class ShoppingListRepositoryImpl implements ShoppingListRepository {
  ShoppingListRepositoryImpl(this._api);

  final HttpDataSource _api;

  @override
  Future<List<ShoppingList>> fetchLists() async {
    try {
      final response = await _api.get<ShoppingListsResponseDto>(
        pathShoppingLists,
        deserializer: ShoppingListsResponseDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<ShoppingList> createList(String name) async {
    try {
      final response = await _api.post<ShoppingListDto>(
        pathShoppingLists,
        body: CreateShoppingListRequestDto(name: name.trim()),
        deserializer: ShoppingListDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<ShoppingList> renameList({
    required String listId,
    required String name,
  }) async {
    try {
      final response = await _api.patch<ShoppingListDto>(
        pathShoppingList(listId),
        body: PatchShoppingListRequestDto(name: name.trim()),
        deserializer: ShoppingListDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> deleteList(String listId) async {
    try {
      await _api.delete<void>(pathShoppingList(listId));
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<ShoppingList> addItem({
    required String listId,
    required String name,
  }) async {
    try {
      final response = await _api.post<ShoppingListDto>(
        pathShoppingListItems(listId),
        body: CreateShoppingListItemRequestDto(name: name.trim()),
        deserializer: ShoppingListDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<ShoppingList> renameItem({
    required String listId,
    required String itemId,
    required String name,
  }) async {
    return _patchItem(
      listId: listId,
      itemId: itemId,
      body: PatchShoppingListItemRequestDto(name: name.trim()),
    );
  }

  @override
  Future<ShoppingList> setItemChecked({
    required String listId,
    required String itemId,
    required bool isChecked,
  }) async {
    return _patchItem(
      listId: listId,
      itemId: itemId,
      body: PatchShoppingListItemRequestDto(isChecked: isChecked),
    );
  }

  @override
  Future<ShoppingList> removeItem({
    required String listId,
    required String itemId,
  }) async {
    try {
      final response = await _api.delete<ShoppingListDto>(
        pathShoppingListItem(listId, itemId),
        deserializer: ShoppingListDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }

  Future<ShoppingList> _patchItem({
    required String listId,
    required String itemId,
    required PatchShoppingListItemRequestDto body,
  }) async {
    try {
      final response = await _api.patch<ShoppingListDto>(
        pathShoppingListItem(listId, itemId),
        body: body,
        deserializer: ShoppingListDto.fromJson,
      );
      return response.toDomain();
    } on CanceledException {
      rethrow;
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
