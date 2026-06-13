import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// Selectable category chip — Material [ChoiceChip], no layout jump on select.
class ProductCategoryChip extends StatelessWidget {
  const ProductCategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final outline = theme.colorScheme.outlineVariant.withValues(alpha: 0.55);

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 2),
      labelPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      side: WidgetStateBorderSide.resolveWith((states) {
        final isSelected = states.contains(WidgetState.selected);
        return BorderSide(
          width: 1,
          color: isSelected ? AppColors.primary : outline,
        );
      }),
      selectedColor: AppColors.primary.withValues(alpha: 0.14),
      backgroundColor: theme.colorScheme.surfaceContainerHighest,
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w500,
        color: selected ? AppColors.primaryDark : theme.colorScheme.onSurface,
      ),
    );
  }
}
