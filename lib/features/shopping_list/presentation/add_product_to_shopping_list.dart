import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../generated/locale_keys.g.dart';
import '../../home/presentation/widgets/home_shopping_section.dart';
import '../domain/shopping_list.dart';
import '../presentation/providers.dart';

/// Adds [productName] to a shopping list (picker when several lists exist).
Future<void> addProductNameToShoppingList(
  BuildContext context,
  WidgetRef ref,
  String productName,
) async {
  final name = productName.trim();
  if (name.isEmpty) return;

  var lists = ref.read(shoppingListsControllerProvider);
  if (lists == null) {
    await ref.read(shoppingListsControllerProvider.notifier).load();
    lists = ref.read(shoppingListsControllerProvider) ?? [];
  }

  if (lists.isEmpty) {
    final list = await ref.read(shoppingListsControllerProvider.notifier).create('');
    await ref.read(shoppingListsControllerProvider.notifier).addItem(list.id, name);
    return;
  }

  if (lists.length == 1) {
    await ref
        .read(shoppingListsControllerProvider.notifier)
        .addItem(lists.first.id, name);
    return;
  }

  if (!context.mounted) return;

  final split = splitShoppingLists(lists);
  final locale = context.locale.toString();
  final selected = await showModalBottomSheet<ShoppingList>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ShoppingListPickerSheet(
      lists: lists!,
      suggested: split.active,
      locale: locale,
    ),
  );

  if (selected == null || !context.mounted) return;
  await ref
      .read(shoppingListsControllerProvider.notifier)
      .addItem(selected.id, name);
}

class _ShoppingListPickerSheet extends StatelessWidget {
  const _ShoppingListPickerSheet({
    required this.lists,
    required this.suggested,
    required this.locale,
  });

  final List<ShoppingList> lists;
  final ShoppingList? suggested;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sorted = [...lists]
      ..sort((a, b) {
        if (suggested != null) {
          if (a.id == suggested!.id) return -1;
          if (b.id == suggested!.id) return 1;
        }
        return b.updatedAt.compareTo(a.updatedAt);
      });

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(middleIndent, 0, middleIndent, middleIndent),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.55,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: lowIndent),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  middleIndent,
                  middleIndent,
                  middleIndent,
                  lowIndent,
                ),
                child: Text(
                  LocaleKeys.product_chooseShoppingList.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: lowIndent),
                  itemCount: sorted.length,
                  separatorBuilder: (_, __) => Divider(
                    height: 1,
                    indent: middleIndent,
                    endIndent: middleIndent,
                    color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                  ),
                  itemBuilder: (context, index) {
                    final list = sorted[index];
                    final displayName = list.resolvedName(locale);
                    final isActive = list.id == suggested?.id;

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: middleIndent,
                      ),
                      leading: const Icon(Icons.checklist_rounded),
                      title: Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: isActive
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                LocaleKeys.home_activeList.tr(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          : null,
                      onTap: () => Navigator.pop(context, list),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
