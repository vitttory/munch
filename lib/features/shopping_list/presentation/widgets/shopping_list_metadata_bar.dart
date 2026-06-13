import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_styles.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../domain/shopping_list.dart';

/// Created / last-updated timestamps for a shopping list detail screen.
class ShoppingListMetadataBar extends StatelessWidget {
  const ShoppingListMetadataBar({
    required this.createdAt,
    required this.updatedAt,
    super.key,
  });

  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = context.locale.toString();
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        middleIndent,
        belowLowIndent,
        middleIndent,
        0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: isDark ? 0.4 : 0.65,
          ),
          borderRadius: AppStyles.cardBorderRadius,
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(
              alpha: isDark ? 0.35 : 0.55,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.04),
              blurRadius: lowIndent,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: _DateColumn(
                  icon: Icons.event_rounded,
                  label: LocaleKeys.shopping_list_createdAt.tr(),
                  date: createdAt,
                  locale: locale,
                ),
              ),
              VerticalDivider(
                width: 1,
                thickness: 1,
                indent: belowLowIndent,
                endIndent: belowLowIndent,
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
              Expanded(
                child: _DateColumn(
                  icon: Icons.update_rounded,
                  label: LocaleKeys.shopping_list_updatedAt.tr(),
                  date: updatedAt,
                  locale: locale,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateColumn extends StatelessWidget {
  const _DateColumn({
    required this.icon,
    required this.label,
    required this.date,
    required this.locale,
  });

  final IconData icon;
  final String label;
  final DateTime date;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dayLabel = _relativeDayLabel(context, date);
    final timeLabel = ShoppingList.formatListTime(date, locale);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: lowIndent,
        vertical: belowLowIndent,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: aboveLowestIndent,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: halfOfLowestIndent),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: halfOfLowestIndent),
          Text(
            dayLabel,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            timeLabel,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  String _relativeDayLabel(BuildContext context, DateTime date) {
    final local = date.toLocal();
    final now = DateTime.now();
    final day = DateTime(local.year, local.month, local.day);
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (day == today) {
      return LocaleKeys.product_today.tr();
    }
    if (day == yesterday) {
      return LocaleKeys.shopping_list_yesterday.tr();
    }
    return ShoppingList.formatListDate(date, locale);
  }
}
