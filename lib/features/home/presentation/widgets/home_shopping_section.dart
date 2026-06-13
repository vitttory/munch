import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_styles.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../../shared/widgets/munch_loader.dart';
import '../../../shopping_list/domain/shopping_list.dart';

const _activeListPreviewItemCount = 3;

typedef ShoppingListSplit = ({ShoppingList? active, List<ShoppingList> recent});

ShoppingListSplit splitShoppingLists(List<ShoppingList> lists) {
  if (lists.isEmpty) return (active: null, recent: []);

  final sorted = [...lists]
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  final withOpenItems = sorted
      .where((l) => l.items.any((item) => !item.isChecked))
      .toList();

  final active = withOpenItems.isNotEmpty ? withOpenItems.first : sorted.first;
  final recent = sorted.where((l) => l.id != active.id).take(4).toList();

  return (active: active, recent: recent);
}

/// Shopping lists block: section title + single grouped card (iOS inset style).
class HomeShoppingSection extends StatelessWidget {
  const HomeShoppingSection({
    required this.isLoading,
    required this.split,
    required this.onOpenList,
    required this.onCreateList,
    super.key,
  });

  final bool isLoading;
  final ShoppingListSplit split;
  final ValueChanged<ShoppingList> onOpenList;
  final VoidCallback onCreateList;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        middleIndent,
        belowMediumIndent,
        middleIndent,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.list_alt_rounded,
                size: belowMediumIndent,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: belowLowIndent),
              Expanded(
                child: Text(
                  LocaleKeys.home_shoppingLists.tr(),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: belowLowIndent),
                minimumSize: Size.zero,
                onPressed: onCreateList,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      CupertinoIcons.add,
                      size: aboveLowestIndent,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: halfOfLowestIndent),
                    Text(
                      LocaleKeys.home_newList.tr(),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: lowIndent),
          DecoratedBox(
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardSurface : theme.colorScheme.surface,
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
            child: ClipRRect(
              borderRadius: AppStyles.cardBorderRadius,
              child: isLoading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: belowHighIndent),
                      child: Center(child: MunchLoader()),
                    )
                  : split.active == null
                  ? _EmptyBody(onCreate: onCreateList)
                  : _ListsBody(
                      split: split,
                      onOpenList: onOpenList,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ListsBody extends StatelessWidget {
  const _ListsBody({
    required this.split,
    required this.onOpenList,
  });

  final ShoppingListSplit split;
  final ValueChanged<ShoppingList> onOpenList;

  @override
  Widget build(BuildContext context) {
    final active = split.active!;
    final recent = split.recent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ActiveRow(
          list: active,
          onTap: () => onOpenList(active),
        ),
        if (recent.isNotEmpty) ...[
          const _InsetDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              lowIndent,
              belowLowIndent,
              lowIndent,
              halfOfLowestIndent,
            ),
            child: Text(
              LocaleKeys.home_recentLists.tr(),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ),
          for (var i = 0; i < recent.length; i++) ...[
            if (i > 0) const _InsetDivider(),
            _RecentRow(
              list: recent[i],
              onTap: () => onOpenList(recent[i]),
            ),
          ],
        ],
      ],
    );
  }
}

class _ActiveRow extends StatelessWidget {
  const _ActiveRow({required this.list, required this.onTap});

  final ShoppingList list;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = context.locale.toString();
    final displayName = list.resolvedName(locale);
    final unchecked = list.items.where((i) => !i.isChecked).toList();
    final openItems = unchecked.take(_activeListPreviewItemCount).toList();
    final hasMoreItems = unchecked.length > _activeListPreviewItemCount;
    final checked = list.items.where((i) => i.isChecked).length;
    final total = list.items.length;
    final progress = total == 0 ? 0.0 : checked / total;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(lowIndent),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _ListAvatar(isActive: true),
                  const SizedBox(width: belowLowIndent),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          LocaleKeys.home_activeList.tr(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          displayName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (total > 0)
                    Text(
                      '$checked/$total',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  const SizedBox(width: halfOfLowestIndent),
                  Icon(
                    CupertinoIcons.chevron_forward,
                    size: aboveLowestIndent,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              if (total > 0) ...[
                const SizedBox(height: belowLowIndent),
                ClipRRect(
                  borderRadius: BorderRadius.circular(halfOfLowestIndent),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: halfOfLowestIndent,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: AppColors.primary,
                  ),
                ),
              ],
              if (openItems.isNotEmpty) ...[
                const SizedBox(height: belowLowIndent),
                ...openItems.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(
                      left: belowHighIndent,
                      bottom: halfOfLowestIndent,
                    ),
                    child: Text(
                      item.name,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (hasMoreItems)
                  Padding(
                    padding: const EdgeInsets.only(
                      left: belowHighIndent,
                      bottom: halfOfLowestIndent,
                    ),
                    child: Text(
                      '…',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ] else if (total > 0)
                Padding(
                  padding: const EdgeInsets.only(
                    left: belowHighIndent,
                    top: belowLowIndent,
                  ),
                  child: Text(
                    LocaleKeys.home_listCompleted.tr(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(
                    left: belowHighIndent,
                    top: belowLowIndent,
                  ),
                  child: Text(
                    LocaleKeys.home_empty.tr(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow({required this.list, required this.onTap});

  final ShoppingList list;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = context.locale.toString();
    final displayName = list.resolvedName(locale);
    final total = list.items.length;
    final checked = list.items.where((i) => i.isChecked).length;
    final subtitle = total == 0
        ? LocaleKeys.home_empty.tr()
        : '$checked/$total';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: lowIndent,
            vertical: belowLowIndent,
          ),
          child: Row(
            children: [
              const _ListAvatar(isActive: false),
              const SizedBox(width: belowLowIndent),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                CupertinoIcons.chevron_forward,
                size: aboveLowestIndent,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListAvatar extends StatelessWidget {
  const _ListAvatar({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: belowHighIndent,
      height: belowHighIndent,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: isActive ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(aboveLowIndent),
      ),
      child: Icon(
        Icons.checklist_rounded,
        size: belowMediumIndent,
        color: AppColors.primary,
      ),
    );
  }
}

class _InsetDivider extends StatelessWidget {
  const _InsetDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: lowIndent,
      endIndent: lowIndent,
      color: Theme.of(context).colorScheme.outlineVariant.withValues(
        alpha: 0.45,
      ),
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: middleIndent,
        vertical: belowHighIndent,
      ),
      child: Column(
        children: [
          Icon(
            Icons.checklist_rounded,
            size: highIndent,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
          ),
          const SizedBox(height: belowLowIndent),
          Text(
            LocaleKeys.home_noShoppingListsYet.tr(),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: lowIndent),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onCreate,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: belowLowIndent),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(aboveLowIndent),
                ),
              ),
              child: Text(LocaleKeys.home_createList.tr()),
            ),
          ),
        ],
      ),
    );
  }
}
