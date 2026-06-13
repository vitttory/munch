import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/cart_item.dart';

part 'cart_provider.g.dart';

@riverpod
class Cart extends _$Cart {
  @override
  List<CartItem> build() => [];

  void addItem(CartItem item) {
    final existing = state.indexWhere((i) => i.id == item.id || i.name == item.name);
    if (existing >= 0) {
      final updated = state[existing].copyWith(
        quantity: state[existing].quantity + item.quantity,
      );
      state = state.toList()..[existing] = updated;
    } else {
      state = [...state, item];
    }
  }

  void addProduct(String productId, String name) {
    addItem(CartItem(id: 'cart-$productId', name: name, productId: productId));
  }

  void addCustom(String name) {
    addItem(CartItem(
      id: 'cart-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
    ));
  }

  void removeItem(String id) {
    state = state.where((i) => i.id != id).toList();
  }

  void updateQuantity(String id, int quantity) {
    if (quantity <= 0) {
      removeItem(id);
      return;
    }
    state = state.map((i) => i.id == id ? i.copyWith(quantity: quantity) : i).toList();
  }

  void clear() => state = [];
}
