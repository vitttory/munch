import '../domain/product.dart';
import '../domain/product_category.dart';

/// Filters products by name and localized category label.
List<Product> filterInventoryProducts(
  List<Product> products,
  String query,
) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return products;
  return products.where((p) {
    final categoryId = normalizeProductCategoryId(p.category);
    return p.name.toLowerCase().contains(q) ||
        categoryId.contains(q) ||
        productCategoryLabel(p.category).toLowerCase().contains(q);
  }).toList();
}

/// Groups by canonical category id; section order by localized label.
Map<String, List<Product>> groupProductsByCategory(
  List<Product> products,
) {
  const uncategorizedId = '';
  final grouped = <String, List<Product>>{};
  for (final product in products) {
    final key = normalizeProductCategoryId(product.category);
    grouped.putIfAbsent(key, () => []).add(product);
  }
  for (final list in grouped.values) {
    list.sort((a, b) => a.name.compareTo(b.name));
  }
  final keys = grouped.keys.toList()
    ..sort((a, b) {
      if (a == uncategorizedId) return 1;
      if (b == uncategorizedId) return -1;
      return productCategoryLabel(a).compareTo(productCategoryLabel(b));
    });
  return {for (final key in keys) key: grouped[key]!};
}
