import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/product.dart';
import '../inventory_card.dart';
import 'inventory_product_slidable.dart';

/// List tile with swipe actions: consume and throw away.
class InventorySwipeableCard extends ConsumerWidget {
  const InventorySwipeableCard({
    super.key,
    required this.product,
    this.onTap,
    this.storageName,
  });

  final Product product;
  final VoidCallback? onTap;
  final String? storageName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InventoryProductSlidable(
      product: product,
      child: InventoryCard(
        product: product,
        onTap: onTap,
        storageName: storageName,
      ),
    );
  }
}
