import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../domain/product.dart';
import 'inventory_products_controller.dart';

export 'inventory_products_controller.dart';

final inventoryProductsControllerProvider =
    StateNotifierProvider<InventoryProductsController, List<Product>?>(
      (ref) => InventoryProductsController(ref.watch(productRepositoryProvider)),
    );
