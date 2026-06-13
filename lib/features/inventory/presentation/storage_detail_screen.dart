import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';
import '../data/inventory_local_provider.dart';
import 'widgets/inventory_swipeable_card.dart';
import 'providers.dart';
import 'show_add_product_flow.dart';

@RoutePage()
class StorageDetailScreen extends ConsumerWidget {
  const StorageDetailScreen({super.key, @PathParam('storageId') required this.storageId});

  final String storageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final local = ref.watch(inventoryLocalProvider);
    final allProducts = ref.watch(inventoryProductsControllerProvider);
    final storage = local.storage(storageId);
    final space = storage != null ? local.space(storage.spaceId) : null;
    final products = (allProducts ?? [])
        .where((p) => p.storageId == storageId)
        .toList();

    if (allProducts == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (storage == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(LocaleKeys.storage_storageNotFound.tr())),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.router.maybePop(),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              storage.name,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            if (space != null)
              Text(
                space.name,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    LocaleKeys.storage_products.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => showAddProductFlow(
                      context,
                      storageId: storageId,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: Text(LocaleKeys.storage_add.tr()),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: products.isEmpty
                ? SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 48),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 64,
                              color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              LocaleKeys.storage_empty.tr(),
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: () => showAddProductFlow(
                                context,
                                storageId: storageId,
                              ),
                              child: Text(LocaleKeys.storage_addProduct.tr()),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final product = products[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InventorySwipeableCard(
                          product: product,
                          onTap: () => context.router.push(
                            ProductDetailRoute(productId: product.id),
                          ),
                        ),
                      );
                    }, childCount: products.length),
                  ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

}
