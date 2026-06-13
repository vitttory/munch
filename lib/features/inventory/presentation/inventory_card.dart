import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../generated/locale_keys.g.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_styles.dart';
import '../domain/product_category.dart';
import '../domain/product.dart';
import '../domain/product_expiry.dart';
import '../domain/product_quantity_format.dart';

/// Card displaying a product with expiry progress and quantity.
class InventoryCard extends StatelessWidget {
  const InventoryCard({
    super.key,
    required this.product,
    this.onTap,
    this.storageName,
  });

  final Product product;
  final String? storageName;
  final VoidCallback? onTap;

  Color _urgencyColor(int daysLeft) => productExpiryColor(daysLeft);

  String _daysText(int daysLeft) => formatExpiryBadge(daysLeft);

  static String _formatDate(DateTime date) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${months[date.month - 1]} ${date.day}';
  }

  String _buildDateLine() {
    return '${LocaleKeys.inventory_useBy.tr()} ${_formatDate(product.adjustedExpiryDate)}';
  }

  @override
  Widget build(BuildContext context) {
    final daysLeft = product.daysUntilExpiry;
    final accentColor = _urgencyColor(daysLeft);
    final metaStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final quantityText = formatProductQuantity(product);

    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: AppStyles.cardBorderRadius,
      elevation: 0,
      shadowColor: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppStyles.cardBorderRadius,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppStyles.cardBorderRadius,
            color: Theme.of(context).colorScheme.surface,
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 24,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(lowIndent),
          child: Row(
            children: [
              _CategoryIcon(
                category: product.category,
                accentColor: accentColor,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      product.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.3,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: halfOfLowestIndent),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          productCategoryLabel(product.category),
                          style: metaStyle,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: belowLowIndent,
                            vertical: tinyIndent,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _daysText(daysLeft),
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: accentColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (storageName != null)
                          Text(
                            storageName!,
                            style: metaStyle,
                          ),
                      ],
                    ),
                    const SizedBox(height: tinyIndent),
                    Text(
                      _buildDateLine(),
                      style: metaStyle,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '($quantityText)',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({
    required this.category,
    required this.accentColor,
  });

  final String category;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final asset = productCategoryIconAsset(category);

    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        asset,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Icon(
          Icons.kitchen_rounded,
          size: 28,
          color: accentColor,
        ),
      ),
    );
  }
}
