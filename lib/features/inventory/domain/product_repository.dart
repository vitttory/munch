import 'product.dart';

abstract class ProductRepository {
  Future<List<Product>> fetchProducts();

  Future<Product> createProduct({
    required String name,
    required String category,
    required DateTime expiryDate,
    required double price,
    double quantity = 1,
    String quantityUnit = 'pcs',
    double? amountPerUnit,
    String? amountPerUnitUnit,
    String? unitLabel,
  });

  Future<Product> updateProduct({
    required String productId,
    String? name,
    String? category,
    DateTime? expiryDate,
    double? price,
    double? quantity,
    String? quantityUnit,
    double? amountPerUnit,
    String? amountPerUnitUnit,
    String? unitLabel,
    bool? isOpened,
  });

  Future<({Product? product, bool deleted})> consumeProduct(String productId);

  Future<void> disposeProduct(String productId);

  Future<void> deleteProduct(String productId);
}
