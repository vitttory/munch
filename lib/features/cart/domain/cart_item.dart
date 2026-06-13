/// Item in the current shopping cart (Metro-style).
class CartItem {
  const CartItem({
    required this.id,
    required this.name,
    this.quantity = 1,
    this.productId,
  });

  final String id;
  final String name;
  final int quantity;
  final String? productId;

  CartItem copyWith({
    String? id,
    String? name,
    int? quantity,
    String? productId,
  }) =>
      CartItem(
        id: id ?? this.id,
        name: name ?? this.name,
        quantity: quantity ?? this.quantity,
        productId: productId ?? this.productId,
      );
}
