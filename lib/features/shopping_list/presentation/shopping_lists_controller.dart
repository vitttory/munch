import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/shopping_list.dart';
import '../domain/shopping_list_repository.dart';

/// [state] is `null` while loading; otherwise loaded lists (may be empty).
class ShoppingListsController extends StateNotifier<List<ShoppingList>?> {
  ShoppingListsController(this._repository) : super(null) {
    load();
  }

  final ShoppingListRepository _repository;

  Future<void> load() async {
    state = await _repository.fetchLists();
  }

  Future<ShoppingList> create(String name) async {
    final list = await _repository.createList(name);
    state = [...(state ?? []), list];
    return list;
  }

  Future<void> renameList(String listId, String name) async {
    final updated = await _repository.renameList(listId: listId, name: name);
    _upsertList(updated);
  }

  Future<void> deleteList(String listId) async {
    await _repository.deleteList(listId);
    state = (state ?? []).where((l) => l.id != listId).toList();
  }

  Future<void> addItem(String listId, String itemName) async {
    final updated = await _repository.addItem(listId: listId, name: itemName);
    _upsertList(updated);
  }

  Future<void> renameItem(String listId, String itemId, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final updated = await _repository.renameItem(
      listId: listId,
      itemId: itemId,
      name: trimmed,
    );
    _upsertList(updated);
  }

  Future<void> toggleItem(String listId, String itemId) async {
    final list = _findList(listId);
    final item = list.items.firstWhere((i) => i.id == itemId);
    final updated = await _repository.setItemChecked(
      listId: listId,
      itemId: itemId,
      isChecked: !item.isChecked,
    );
    _upsertList(updated);
  }

  Future<void> removeItem(String listId, String itemId) async {
    final updated = await _repository.removeItem(
      listId: listId,
      itemId: itemId,
    );
    _upsertList(updated);
  }

  Future<void> shareList(ShoppingList list, {String locale = 'en'}) async {
    final text = list.toShareableText(locale);
    try {
      await Share.share(
        text,
        subject: list.resolvedName(locale),
        sharePositionOrigin: const Rect.fromLTWH(0, 0, 100, 100),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
    }
  }

  void _upsertList(ShoppingList list) {
    final current = state ?? [];
    final index = current.indexWhere((l) => l.id == list.id);
    final next = [...current];
    if (index < 0) {
      next.add(list);
    } else {
      next[index] = list;
    }
    state = next;
  }

  ShoppingList _findList(String listId) {
    return (state ?? []).firstWhere((l) => l.id == listId);
  }
}
