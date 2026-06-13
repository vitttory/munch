import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../domain/product.dart';
import '../providers.dart';

/// Wraps [child] with consume / throw-away swipe actions.
class InventoryProductSlidable extends ConsumerWidget {
  const InventoryProductSlidable({
    super.key,
    required this.product,
    required this.child,
  });

  final Product product;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isExpired = product.daysUntilExpiry <= 0;
    final controller = ref.read(inventoryProductsControllerProvider.notifier);

    return Slidable(
      key: ValueKey('slidable-${product.id}'),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: isExpired ? 0.34 : 0.68,
        children: [
          if (!isExpired)
            SlidableAction(
              onPressed: (_) => controller.consumeProduct(product.id),
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              icon: Icons.restaurant_rounded,
              label: LocaleKeys.product_consume.tr(),
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(12),
              ),
            ),
          SlidableAction(
            onPressed: (_) => controller.disposeProduct(product.id),
            backgroundColor: AppColors.danger,
            foregroundColor: Colors.white,
            icon: Icons.delete_outline_rounded,
            label: LocaleKeys.product_throwAway.tr(),
            borderRadius: BorderRadius.horizontal(
              left: isExpired ? const Radius.circular(12) : Radius.zero,
              right: const Radius.circular(12),
            ),
          ),
        ],
      ),
      child: child,
    );
  }
}
