import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/product.dart';
import '../domain/product_repository.dart';

/// `null` = loading; otherwise loaded products (may be empty).
class InventoryProductsController extends StateNotifier<List<Product>?> {
  InventoryProductsController(this._repository) : super(null) {
    load();
  }

  final ProductRepository _repository;

  Future<void> load() async {
    state = await _repository.fetchProducts();
  }

  Future<Product> create({
    required String name,
    required String category,
    required DateTime expiryDate,
    required double price,
    double quantity = 1,
    String quantityUnit = 'pcs',
    double? amountPerUnit,
    String? amountPerUnitUnit,
    String? unitLabel,
  }) async {
    final product = await _repository.createProduct(
      name: name,
      category: category,
      expiryDate: expiryDate,
      price: price,
      quantity: quantity,
      quantityUnit: quantityUnit,
      amountPerUnit: amountPerUnit,
      amountPerUnitUnit: amountPerUnitUnit,
      unitLabel: unitLabel,
    );
    state = [...(state ?? []), product];
    return product;
  }

  Future<void> updateProduct(Product product) async {
    final previous = state?.firstWhereOrNull((p) => p.id == product.id);
    final updated = await _repository.updateProduct(
      productId: product.id,
      name: product.name,
      category: product.category,
      expiryDate: product.expiryDate,
      price: product.price,
      quantity: product.quantity,
      quantityUnit: product.quantityUnit,
      amountPerUnit: product.amountPerUnit,
      amountPerUnitUnit: product.amountPerUnitUnit,
      unitLabel: product.unitLabel,
    );
    _upsert(updated, previous: previous);
  }

  Future<void> consumeProduct(String productId) async {
    final previous = state?.firstWhereOrNull((p) => p.id == productId);
    final result = await _repository.consumeProduct(productId);
    if (result.deleted) {
      state = (state ?? []).where((p) => p.id != productId).toList();
      return;
    }
    if (result.product != null) {
      _upsert(result.product!, previous: previous);
    }
  }

  Future<void> disposeProduct(String productId) async {
    await _repository.disposeProduct(productId);
    state = (state ?? []).where((p) => p.id != productId).toList();
  }

  Future<void> deleteProduct(String productId) async {
    await _repository.deleteProduct(productId);
    state = (state ?? []).where((p) => p.id != productId).toList();
  }

  Future<void> toggleProductOpened(String productId) async {
    final previous = state?.firstWhereOrNull((p) => p.id == productId);
    if (previous == null) return;

    final updated = await _repository.updateProduct(
      productId: productId,
      isOpened: !previous.isOpened,
    );
    _upsert(updated, previous: previous);
  }

  void _upsert(Product product, {Product? previous}) {
    final merged = previous != null
        ? product.copyWith(
            caloriesPer100g: previous.caloriesPer100g,
            nutriments: previous.nutriments,
          )
        : product;
    final current = state ?? [];
    final index = current.indexWhere((p) => p.id == merged.id);
    final next = [...current];
    if (index < 0) {
      next.add(merged);
    } else {
      next[index] = merged;
    }
    state = next;
  }
}
