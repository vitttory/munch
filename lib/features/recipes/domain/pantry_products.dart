import '../../inventory/domain/product.dart';

extension RecipePantryProduct on Product {
  bool get isExpiredForRecipes => daysUntilExpiry < 0;
}

List<Product> freshPantryProducts(Iterable<Product> products) =>
    products.where((p) => !p.isExpiredForRecipes).toList();

int expiredPantryCount(Iterable<Product> products) =>
    products.where((p) => p.isExpiredForRecipes).length;
