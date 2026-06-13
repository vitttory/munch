import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../core/constants/app_styles.dart';
import '../data/inventory_local_provider.dart';
import '../domain/storage.dart';
import 'providers.dart';

@RoutePage()
class SpaceDetailScreen extends ConsumerWidget {
  const SpaceDetailScreen({
    super.key,
    @PathParam('spaceId') required this.spaceId,
  });

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final local = ref.watch(inventoryLocalProvider);
    final allProducts = ref.watch(inventoryProductsControllerProvider) ?? [];
    final space = local.space(spaceId);
    final storages = local.storagesInSpace(spaceId);

    if (space == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(LocaleKeys.storage_spaceNotFound.tr())),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.router.maybePop(),
        ),
        title: Text(
          space.name,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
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
                    LocaleKeys.storage_storages.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        _showAddStorageDialog(context, ref, spaceId),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: Text(LocaleKeys.storage_add.tr()),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                if (index == storages.length) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: _AddStorageCard(
                      onTap: () => _showAddStorageDialog(context, ref, spaceId),
                    ),
                  );
                }
                final storage = storages[index];
                final productCount = allProducts
                    .where((p) => p.storageId == storage.id)
                    .length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _StorageCard(
                    storage: storage,
                    productCount: productCount,
                    onTap: () => context.router.push(
                      StorageDetailRoute(storageId: storage.id),
                    ),
                  ),
                );
              }, childCount: storages.length + 1),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddStorageDialog(
    BuildContext context,
    WidgetRef ref,
    String spaceId,
  ) {
    final nameController = TextEditingController();
    StorageType selectedType = StorageType.fridge;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => Container(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  LocaleKeys.storage_newStorage.tr(),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(hintText: LocaleKeys.common_name.tr()),
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                Text(LocaleKeys.common_type.tr(), style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: StorageType.values.map((type) {
                    final selected = selectedType == type;
                    return ChoiceChip(
                      label: Text(_storageTypeName(type)),
                      selected: selected,
                      onSelected: (_) => setState(() => selectedType = type),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isNotEmpty) {
                      ref
                          .read(inventoryLocalControllerProvider.notifier)
                          .addStorage(
                            Storage(
                              id: 'st-${DateTime.now().millisecondsSinceEpoch}',
                              spaceId: spaceId,
                              name: name,
                              type: selectedType,
                            ),
                          );
                      if (context.mounted) Navigator.pop(ctx);
                    }
                  },
                  child: Text(LocaleKeys.storage_add.tr()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _storageTypeName(StorageType t) {
  switch (t) {
    case StorageType.fridge:
      return LocaleKeys.storage_fridge.tr();
    case StorageType.freezer:
      return LocaleKeys.storage_freezer.tr();
    case StorageType.cabinet:
      return LocaleKeys.storage_cabinet.tr();
    case StorageType.pantry:
      return LocaleKeys.storage_pantry.tr();
  }
}

class _StorageCard extends StatelessWidget {
  const _StorageCard({
    required this.storage,
    required this.productCount,
    required this.onTap,
  });

  final Storage storage;
  final int productCount;
  final VoidCallback onTap;

  IconData _iconForType(StorageType type) {
    switch (type) {
      case StorageType.fridge:
        return Icons.kitchen_rounded;
      case StorageType.freezer:
        return Icons.ac_unit_rounded;
      case StorageType.cabinet:
        return Icons.kitchen;
      case StorageType.pantry:
        return Icons.store_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppStyles.cardBorderRadius,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: AppStyles.cardBorderRadius,
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _iconForType(storage.type),
                  color: Theme.of(context).colorScheme.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      storage.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      LocaleKeys.storage_productsCount.tr(namedArgs: {'count': productCount.toString()}),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddStorageCard extends StatelessWidget {
  const _AddStorageCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppStyles.cardBorderRadius,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.6),
            borderRadius: AppStyles.cardBorderRadius,
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.outlineVariant.withValues(alpha: 0.8),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                LocaleKeys.storage_addStorage.tr(),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
