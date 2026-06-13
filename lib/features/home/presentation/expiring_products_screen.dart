import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_styles.dart';
import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';
import '../../inventory/presentation/providers.dart';
import '../../inventory/domain/product.dart';
import '../../inventory/presentation/widgets/inventory_swipeable_card.dart';

const expiringSoonDaysThreshold = 7;

List<Product> expiringProducts(List<Product> products) {
  return products
      .where((p) => p.daysUntilExpiry <= expiringSoonDaysThreshold)
      .toList()
    ..sort((a, b) => a.adjustedExpiryDate.compareTo(b.adjustedExpiryDate));
}

List<Product> filterProductsByQuery(List<Product> products, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return products;
  return products
      .where((product) => product.name.toLowerCase().contains(q))
      .toList();
}

@RoutePage()
class ExpiringProductsScreen extends ConsumerStatefulWidget {
  const ExpiringProductsScreen({super.key});

  @override
  ConsumerState<ExpiringProductsScreen> createState() =>
      _ExpiringProductsScreenState();
}

class _ExpiringProductsScreenState extends ConsumerState<ExpiringProductsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final products = ref.watch(inventoryProductsControllerProvider);
    if (products == null) {
      return Scaffold(
        appBar: AppBar(title: Text(LocaleKeys.home_expiringSoon.tr())),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final allItems = expiringProducts(products);
    final items = filterProductsByQuery(allItems, _query);

    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.home_expiringSoon.tr()),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              middleIndent,
              belowLowIndent,
              middleIndent,
              belowLowIndent,
            ),
            child: SearchBar(
              controller: _searchController,
              hintText: LocaleKeys.storage_searchHint.tr(),
              leading: const Icon(Icons.search_rounded),
              trailing: _query.isEmpty
                  ? null
                  : [
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                    ],
              onChanged: (value) => setState(() => _query = value),
              elevation: WidgetStateProperty.all(0),
              backgroundColor: WidgetStateProperty.all(
                theme.colorScheme.surfaceContainerHighest,
              ),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: AppStyles.cardBorderRadius,
                  side: BorderSide(
                    color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ),
          ),
          if (allItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(middleIndent, 0, middleIndent, belowLowIndent),
              child: Text(
                LocaleKeys.storage_productsCount.tr(
                  namedArgs: {'count': '${items.length}'},
                ),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Expanded(
            child: allItems.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(middleIndent),
                      child: Text(
                        LocaleKeys.home_nothingExpiresSoon.tr(),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  )
                : items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(middleIndent),
                          child: Text(
                            LocaleKeys.storage_noSearchResults.tr(),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          middleIndent,
                          0,
                          middleIndent,
                          extremelyHighIndent,
                        ),
                        itemCount: items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: belowLowIndent),
                        itemBuilder: (context, index) {
                          final product = items[index];
                          return InventorySwipeableCard(
                            product: product,
                            onTap: () => context.router.push(
                              ProductDetailRoute(productId: product.id),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
