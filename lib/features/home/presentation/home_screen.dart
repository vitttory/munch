import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';
import '../../scan/presentation/show_scan_bottom_sheet.dart';
import '../../inventory/presentation/providers.dart';
import '../../inventory/presentation/widgets/inventory_swipeable_card.dart';
import '../../shopping_list/presentation/providers.dart';
import '../../../shared/widgets/munch_form_bottom_sheet.dart';
import 'expiring_products_screen.dart';
import 'widgets/home_section_header.dart';
import 'widgets/home_shopping_section.dart';

const _homeExpiringPreviewCount = 4;

@RoutePage()
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(inventoryProductsControllerProvider) ?? [];
    final shoppingLists = ref.watch(shoppingListsControllerProvider);
    final allExpiring = expiringProducts(products);
    final preview = allExpiring.take(_homeExpiringPreviewCount).toList();
    final hasMoreExpiring = allExpiring.length > preview.length;
    final theme = Theme.of(context);

    return Scaffold(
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
                LocaleKeys.home_title.tr(),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
              centerTitle: false,
              actions: [
                IconButton(
                  onPressed: () => showScanBottomSheet(context),
                  icon: const Icon(Icons.barcode_reader),
                  tooltip: LocaleKeys.home_scanProduct.tr(),
                ),
              ],
            ),
          ),
        ],
        body: RefreshIndicator(
          onRefresh: () => _refreshHome(ref),
          child: Builder(
            builder: (context) => CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverOverlapInjector(
                  handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                    context,
                  ),
                ),
                SliverToBoxAdapter(
                  child: HomeSectionHeader(
                    title: LocaleKeys.home_expiringSoon.tr(),
                    icon: Icons.schedule_rounded,
                    iconColor: AppColors.warning,
                    seeAllLabel: LocaleKeys.home_seeAll.tr(),
                    onSeeAll: allExpiring.isEmpty
                        ? null
                        : () => context.router.push(
                            const ExpiringProductsRoute(),
                          ),
                  ),
                ),
                if (preview.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: middleIndent,
                      ),
                      child: _EmptyExpiringBanner(),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: middleIndent,
                    ),
                    sliver: SliverList.separated(
                      itemCount: preview.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: belowLowIndent),
                      itemBuilder: (context, index) {
                        final product = preview[index];
                        return InventorySwipeableCard(
                          product: product,
                          onTap: () => context.router.push(
                            ProductDetailRoute(productId: product.id),
                          ),
                        );
                      },
                    ),
                  ),
                if (hasMoreExpiring)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        middleIndent,
                        belowLowIndent,
                        middleIndent,
                        0,
                      ),
                      child: Text(
                        LocaleKeys.home_moreExpiring.tr(
                          namedArgs: {
                            'count': '${allExpiring.length - preview.length}',
                          },
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: HomeShoppingSection(
                    isLoading: shoppingLists == null,
                    split: splitShoppingLists(shoppingLists ?? []),
                    onOpenList: (list) => context.router.push(
                      ShoppingListDetailRoute(listId: list.id),
                    ),
                    onCreateList: () => _showCreateListSheet(context, ref),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: extremelyHighIndent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _refreshHome(WidgetRef ref) async {
    ref.invalidate(shoppingListsControllerProvider);
    ref.invalidate(inventoryProductsControllerProvider);
  }

  void _showCreateListSheet(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showMunchFormBottomSheet(
      context: context,
      builder: (ctx) => MunchBottomSheetSurface(
        child: Padding(
          padding: const EdgeInsets.all(middleIndent),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: veryHighIndent,
                  height: halfOfLowestIndent,
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                    borderRadius: BorderRadius.circular(tinyIndent),
                  ),
                ),
              ),
              const SizedBox(height: middleIndent),
              Text(
                LocaleKeys.home_newShoppingList.tr(),
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: lowIndent),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: LocaleKeys.home_listNameHint.tr(),
                ),
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (v) => _createList(context, ref, v, () {
                  if (ctx.mounted) Navigator.pop(ctx);
                }),
              ),
              const SizedBox(height: middleIndent),
              FilledButton(
                onPressed: () => _createList(context, ref, controller.text, () {
                  if (ctx.mounted) Navigator.pop(ctx);
                }),
                child: Text(LocaleKeys.common_create.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _createList(
    BuildContext context,
    WidgetRef ref,
    String rawName,
    VoidCallback onDone,
  ) async {
    final list = await ref
        .read(shoppingListsControllerProvider.notifier)
        .create(rawName.trim());
    onDone();
    if (!context.mounted) return;
    await context.router.push(ShoppingListDetailRoute(listId: list.id));
  }
}

class _EmptyExpiringBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(middleIndent),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(aboveLowIndent),
      ),
      child: Row(
        children: [
          Icon(
            Icons.celebration_outlined,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: lowIndent),
          Expanded(
            child: Text(
              LocaleKeys.home_nothingExpiresSoon.tr(),
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
