import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_styles.dart';
import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../shared/widgets/munch_loader.dart';
import '../domain/inventory_defaults.dart';
import 'providers.dart';
import '../domain/product.dart';
import '../domain/product_category.dart';
import 'widgets/inventory_compact_tile.dart';
import 'widgets/inventory_swipeable_card.dart';
import 'inventory_product_list_utils.dart';
import 'show_add_product_flow.dart';
import 'widgets/storage_empty_state.dart';

enum _StorageListViewMode { detailed, compact }

@RoutePage()
class SpacesScreen extends ConsumerStatefulWidget {
  const SpacesScreen({super.key});

  @override
  ConsumerState<SpacesScreen> createState() => _SpacesScreenState();
}

class _SpacesScreenState extends ConsumerState<SpacesScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  String _query = '';
  _StorageListViewMode _viewMode = _StorageListViewMode.detailed;

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refreshStorage() async {
    await ref.read(inventoryProductsControllerProvider.notifier).load();
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(inventoryProductsControllerProvider);
    final theme = Theme.of(context);

    if (products == null) {
      return const Scaffold(body: Center(child: MunchLoader()));
    }

    final isEmpty = products.isEmpty;
    final filtered = filterInventoryProducts(products, _query);
    final grouped = groupProductsByCategory(filtered);
    final onAddProduct = () => showAddProductFlow(
          context,
          storageId: kDefaultStorageId,
        );

    if (isEmpty) {
      return Scaffold(
        appBar: AppBar(
          surfaceTintColor: Colors.transparent,
          title: Text(
            LocaleKeys.storage_title.tr(),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        body: RefreshIndicator(
          onRefresh: _refreshStorage,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: StorageEmptyState(onAdd: onAddProduct),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onAddProduct,
        icon: const Icon(Icons.add_rounded, size: 22),
        label: Text(LocaleKeys.storage_addProduct.tr()),
      ),
      body: NestedScrollView(
        floatHeaderSlivers: true,
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverOverlapAbsorber(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            sliver: SliverAppBar(
              floating: true,
              snap: true,
              surfaceTintColor: Colors.transparent,
              title: Text(
                LocaleKeys.storage_title.tr(),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              centerTitle: false,
              actions: [
                IconButton(
                  icon: Icon(
                    _viewMode == _StorageListViewMode.detailed
                        ? Icons.format_list_bulleted_rounded
                        : Icons.view_agenda_outlined,
                  ),
                  tooltip: _viewMode == _StorageListViewMode.detailed
                      ? LocaleKeys.storage_viewCompact.tr()
                      : LocaleKeys.storage_viewDetailed.tr(),
                  onPressed: () => setState(() {
                    _viewMode = _viewMode == _StorageListViewMode.detailed
                        ? _StorageListViewMode.compact
                        : _StorageListViewMode.detailed;
                  }),
                ),
              ],
            ),
          ),
        ],
        body: RefreshIndicator(
          onRefresh: _refreshStorage,
          child: Scrollbar(
            controller: _scrollController,
            thumbVisibility: true,
            interactive: true,
            child: Builder(
              builder: (context) => CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverOverlapInjector(
                    handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                      context,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      middleIndent,
                      belowLowIndent,
                      middleIndent,
                      lowIndent,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          LocaleKeys.storage_subtitle.tr(),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: lowIndent),
                        SearchBar(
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
                                color: theme.colorScheme.outlineVariant
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                        ),
                        if (products.isNotEmpty) ...[
                          const SizedBox(height: belowLowIndent),
                          Text(
                            LocaleKeys.storage_productsCount.tr(
                              namedArgs: {'count': '${filtered.length}'},
                            ),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (filtered.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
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
                    ),
                  )
                else
                  ..._categorySlivers(
                    context,
                    grouped,
                    uncategorizedLabel:
                        LocaleKeys.storage_uncategorized.tr(),
                    compact: _viewMode == _StorageListViewMode.compact,
                  ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: extremelyHighIndent),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }

  List<Widget> _categorySlivers(
    BuildContext context,
    Map<String, List<Product>> grouped, {
    required String uncategorizedLabel,
    required bool compact,
  }) {
    final slivers = <Widget>[];
    for (final entry in grouped.entries) {
      final title = entry.key.isEmpty
          ? uncategorizedLabel
          : productCategoryLabel(entry.key);
      slivers.add(
        SliverToBoxAdapter(
          child: _CategorySectionHeader(title: title),
        ),
      );
      if (compact) {
        slivers.add(
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              middleIndent,
              0,
              middleIndent,
              belowLowIndent,
            ),
            sliver: SliverToBoxAdapter(
              child: _CompactCategoryList(
                products: entry.value,
                onProductTap: (product) => context.router.push(
                  ProductDetailRoute(productId: product.id),
                ),
              ),
            ),
          ),
        );
      } else {
        slivers.add(
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              middleIndent,
              0,
              middleIndent,
              belowLowIndent,
            ),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final product = entry.value[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: belowLowIndent),
                  child: InventorySwipeableCard(
                    product: product,
                    onTap: () => context.router.push(
                      ProductDetailRoute(productId: product.id),
                    ),
                  ),
                );
              }, childCount: entry.value.length),
            ),
          ),
        );
      }
    }
    return slivers;
  }
}

class _CompactCategoryList extends StatelessWidget {
  const _CompactCategoryList({
    required this.products,
    required this.onProductTap,
  });

  final List<Product> products;
  final ValueChanged<Product> onProductTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDark ? theme.colorScheme.surface : theme.colorScheme.surface,
        borderRadius: AppStyles.cardBorderRadius,
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(
            alpha: isDark ? 0.35 : 0.65,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: lowIndent,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < products.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: lowIndent,
                endIndent: lowIndent,
                color: theme.colorScheme.outlineVariant.withValues(
                  alpha: 0.5,
                ),
              ),
            InventoryCompactSwipeableTile(
              product: products[i],
              onTap: () => onProductTap(products[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategorySectionHeader extends StatelessWidget {
  const _CategorySectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        middleIndent,
        belowMediumIndent,
        middleIndent,
        belowLowIndent,
      ),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

