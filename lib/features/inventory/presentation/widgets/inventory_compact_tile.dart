import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../domain/product.dart';
import '../../domain/product_expiry.dart';
import '../../domain/product_quantity_format.dart';
import 'inventory_product_slidable.dart';

/// Compact list row: expiry dot · name · (quantity), with swipe actions.
class InventoryCompactSwipeableTile extends StatelessWidget {
  const InventoryCompactSwipeableTile({
    super.key,
    required this.product,
    required this.onTap,
  });

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = productExpiryColor(product.daysUntilExpiry);
    final quantityText = formatProductQuantity(product);

    return InventoryProductSlidable(
      product: product,
      child: Material(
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
                _ExpiryDot(color: accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '($quantityText)',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpiryDot extends StatelessWidget {
  const _ExpiryDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.45),
            blurRadius: 4,
            spreadRadius: 0.5,
          ),
        ],
      ),
    );
  }
}
