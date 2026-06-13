import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_styles.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../shared/widgets/munch_borderless_text_field.dart';
import '../../../shared/widgets/munch_form_bottom_sheet.dart';
import '../../../shared/widgets/munch_loader.dart';
import 'providers.dart';
import '../domain/shopping_list.dart';
import 'widgets/shopping_list_metadata_bar.dart';

@RoutePage()
class ShoppingListDetailScreen extends ConsumerWidget {
  const ShoppingListDetailScreen({
    super.key,
    @PathParam('listId') required this.listId,
  });

  final String listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(shoppingListsControllerProvider);
    if (lists == null) {
      return const Scaffold(body: Center(child: MunchLoader()));
    }

    ShoppingList? list;
    for (final l in lists) {
      if (l.id == listId) {
        list = l;
        break;
      }
    }

    if (list == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(LocaleKeys.shopping_list_listNotFound.tr())),
      );
    }

    final selectedList = list;
    final locale = context.locale.toString();
    final theme = Theme.of(context);
    final checked = selectedList.items.where((i) => i.isChecked).length;
    final total = selectedList.items.length;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: belowLowIndent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.router.maybePop(),
        ),
        title: MunchTitleField(
          forAppBar: true,
          value: selectedList.resolvedName(locale),
          onCommit: (raw) {
            final trimmed = raw.trim();
            final defaultName = ShoppingList.formatDefaultListName(
              selectedList.createdAt,
              locale,
            );
            final name = trimmed.isEmpty || trimmed == defaultName
                ? ''
                : trimmed;
            ref
                .read(shoppingListsControllerProvider.notifier)
                .renameList(listId, name);
          },
        ),
        actions: [
          if (total > 0)
            Padding(
              padding: const EdgeInsets.only(right: belowLowIndent),
              child: Center(
                child: Text(
                  '$checked/$total',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          IconButton(
            icon: Icon(
              Icons.delete_outline_rounded,
              color: theme.colorScheme.error,
            ),
            onPressed: () =>
                confirmDeleteShoppingList(context, ref, selectedList, locale),
            tooltip: LocaleKeys.shopping_list_deleteList.tr(),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () => ref
                .read(shoppingListsControllerProvider.notifier)
                .shareList(selectedList, locale: locale),
            tooltip: LocaleKeys.shopping_list_share.tr(),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _ShoppingListScrollBody(
              list: selectedList,
              onAddItem: () => _showAddItemSheet(context, ref, listId),
              onToggleItem: (itemId) => ref
                  .read(shoppingListsControllerProvider.notifier)
                  .toggleItem(listId, itemId),
              onRemoveItem: (itemId) => ref
                  .read(shoppingListsControllerProvider.notifier)
                  .removeItem(listId, itemId),
              onRenameItem: (itemId, name) => ref
                  .read(shoppingListsControllerProvider.notifier)
                  .renameItem(listId, itemId, name),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(middleIndent),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _showAddItemSheet(context, ref, listId),
                  icon: const Icon(Icons.add),
                  label: Text(LocaleKeys.shopping_list_addItem.tr()),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddItemSheet(BuildContext context, WidgetRef ref, String listId) {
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
                LocaleKeys.shopping_list_addItem.tr(),
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: lowIndent),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: LocaleKeys.shopping_list_itemName.tr(),
                ),
                autofocus: true,
                onSubmitted: (v) =>
                    _submitNewItem(context, ref, ctx, listId, v),
              ),
              const SizedBox(height: middleIndent),
              FilledButton(
                onPressed: () =>
                    _submitNewItem(context, ref, ctx, listId, controller.text),
                child: Text(LocaleKeys.common_add.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _submitNewItem(
  BuildContext context,
  WidgetRef ref,
  BuildContext sheetContext,
  String listId,
  String rawName,
) async {
  final name = rawName.trim();
  if (name.isEmpty) return;
  await ref
      .read(shoppingListsControllerProvider.notifier)
      .addItem(listId, name);
  if (sheetContext.mounted) Navigator.pop(sheetContext);
}

class _ShoppingListScrollBody extends StatefulWidget {
  const _ShoppingListScrollBody({
    required this.list,
    required this.onAddItem,
    required this.onToggleItem,
    required this.onRemoveItem,
    required this.onRenameItem,
  });

  final ShoppingList list;
  final VoidCallback onAddItem;
  final ValueChanged<String> onToggleItem;
  final ValueChanged<String> onRemoveItem;
  final void Function(String itemId, String name) onRenameItem;

  @override
  State<_ShoppingListScrollBody> createState() =>
      _ShoppingListScrollBodyState();
}

class _ShoppingListScrollBodyState extends State<_ShoppingListScrollBody> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = widget.list.items;
    final itemCount = items.isEmpty ? 2 : items.length + 1;
    final bottomPad =
        MediaQuery.paddingOf(context).bottom + middleIndent + highIndent;

    return Scrollbar(
      controller: _scrollController,
      thumbVisibility: true,
      interactive: true,
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.only(bottom: bottomPad),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ShoppingListMetadataBar(
                  createdAt: widget.list.createdAt,
                  updatedAt: widget.list.updatedAt,
                ),
                const SizedBox(height: lowIndent),
              ],
            );
          }

          if (items.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: middleIndent),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.sizeOf(context).height * 0.28,
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.checklist_outlined,
                        size: 64,
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.5,
                        ),
                      ),
                      const SizedBox(height: lowIndent),
                      Text(
                        LocaleKeys.shopping_list_noItemsYet.tr(),
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: belowLowIndent),
                      OutlinedButton.icon(
                        onPressed: widget.onAddItem,
                        icon: const Icon(Icons.add),
                        label: Text(LocaleKeys.shopping_list_addItem.tr()),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final item = items[index - 1];
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              middleIndent,
              0,
              middleIndent,
              belowLowIndent,
            ),
            child: _ListItemRow(
              item: item,
              onToggle: () => widget.onToggleItem(item.id),
              onRemove: () => widget.onRemoveItem(item.id),
              onRename: (name) => widget.onRenameItem(item.id, name),
            ),
          );
        },
      ),
    );
  }
}

Future<void> confirmDeleteShoppingList(
  BuildContext context,
  WidgetRef ref,
  ShoppingList list,
  String locale,
) async {
  final displayName = list.resolvedName(locale);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(LocaleKeys.shopping_list_deleteListTitle.tr()),
      content: Text(
        LocaleKeys.shopping_list_deleteListMessage.tr(
          namedArgs: {'name': displayName},
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(LocaleKeys.common_cancel.tr()),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(ctx).colorScheme.error,
          ),
          child: Text(LocaleKeys.shopping_list_deleteList.tr()),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  await ref.read(shoppingListsControllerProvider.notifier).deleteList(list.id);
  if (context.mounted) context.router.maybePop();
}

class _ListItemRow extends StatelessWidget {
  const _ListItemRow({
    required this.item,
    required this.onToggle,
    required this.onRemove,
    required this.onRename,
  });

  final ShoppingListItem item;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  final ValueChanged<String> onRename;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nameStyle = theme.textTheme.bodyLarge?.copyWith(
      fontWeight: FontWeight.w500,
      decoration: item.isChecked ? TextDecoration.lineThrough : null,
      color: item.isChecked
          ? theme.colorScheme.onSurfaceVariant
          : theme.colorScheme.onSurface,
    );

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: AppStyles.cardBorderRadius,
      child: Padding(
        padding: const EdgeInsets.only(
          left: halfOfLowestIndent,
          right: belowLowIndent,
          top: belowLowIndent,
          bottom: halfOfLowestIndent,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: onRemove,
              color: theme.colorScheme.error,
            ),
            Expanded(
              child: MunchBorderlessField(
                value: item.name,
                style: nameStyle,
                onCommit: onRename,
              ),
            ),
            Checkbox(value: item.isChecked, onChanged: (_) => onToggle()),
          ],
        ),
      ),
    );
  }
}
