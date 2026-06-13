import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../generated/locale_keys.g.dart';
import '../../../shared/money/app_currency.dart';
import '../../../shared/money/currency_provider.dart';
import '../../../shared/money/exchange_rate_provider.dart';
import '../../../shared/money/money_format.dart';
import '../../../shared/notifications/app_notification_controller.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_styles.dart';
import '../domain/product_category.dart';
import '../../shopping_list/presentation/add_product_to_shopping_list.dart';
import '../data/inventory_local_provider.dart';
import '../data/providers.dart';
import '../domain/product.dart';
import '../domain/product_quantity_format.dart';
import '../../../shared/widgets/munch_glass_back_button.dart';
import 'widgets/product_quantity_editor.dart';
import 'providers.dart';

@RoutePage()
class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({
    super.key,
    @PathParam('productId') required this.productId,
  });

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(inventoryProductsControllerProvider);
    final local = ref.watch(inventoryLocalProvider);
    final product = products?.firstWhereOrNull((p) => p.id == productId);
    final storage = product != null ? local.storage(product.storageId) : null;
    final space = storage != null ? local.space(storage.spaceId) : null;

    if (products == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (product == null) {
      return Scaffold(
        appBar: AppBar(leading: const MunchGlassBackButton()),
        body: Center(child: Text(LocaleKeys.product_productNotFound.tr())),
      );
    }

    final isExpired = product.daysUntilExpiry <= 0;
    final currency = ref.watch(appCurrencyProvider);
    final fxRate = readUsdUahRate(ref);
    final controller = ref.read(inventoryProductsControllerProvider.notifier);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            stretch: true,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            leading: const MunchGlassBackButton(),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.blurBackground,
              ],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    productCategoryIconAsset(product.category),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.08),
                      child: Icon(
                        Icons.kitchen_rounded,
                        size: 80,
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  // Subtle gradient overlay for depth
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.12),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                middleIndent,
                middleIndent,
                middleIndent,
                highIndent,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                              ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${formatProductQuantity(product)})',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                  if (space != null && storage != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${storage.name} · ${space.name}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  _CategoryChip(category: product.category),
                  const SizedBox(height: 16),
                  _ProductMetaPanel(
                    product: product,
                    currency: currency,
                    fxRate: fxRate,
                    onUpdate: (p) => controller.updateProduct(p),
                  ),
                  const SizedBox(height: 24),
                  ProductQuantityEditor(
                    product: product,
                    onUpdate: (p) => controller.updateProduct(p),
                  ),
                  const SizedBox(height: 24),
                  if (product.isOpened) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primaryContainer.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              LocaleKeys.product_openedExpiryHalved.tr(),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  if (product.caloriesPer100g != null ||
                      (product.nutriments != null &&
                          product.nutriments!.isNotEmpty)) ...[
                    const SizedBox(height: 24),
                    const Divider(height: 1),
                    const SizedBox(height: 20),
                    Text(
                      LocaleKeys.product_nutrition.tr(),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (product.caloriesPer100g != null)
                      _InfoTile(
                        icon: Icons.local_fire_department_rounded,
                        label: LocaleKeys.product_calories.tr(),
                        value: LocaleKeys.product_caloriesPer100g.tr(
                          namedArgs: {
                            'count': product.caloriesPer100g!
                                .round()
                                .toString(),
                          },
                        ),
                      ),
                    if (product.nutriments != null &&
                        product.nutriments!.isNotEmpty) ...[
                      if (product.caloriesPer100g != null)
                        const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: product.nutriments!.entries.map((e) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${e.key}: ${e.value}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                  const SizedBox(height: 24),
                  if (!isExpired) ...[
                    _DetailSecondaryButton(
                      icon: product.isOpened
                          ? Icons.radio_button_unchecked
                          : Icons.check_circle_outline_rounded,
                      label: product.isOpened
                          ? LocaleKeys.product_markUnopened.tr()
                          : LocaleKeys.product_markOpened.tr(),
                      onPressed: () =>
                          controller.toggleProductOpened(product.id),
                    ),
                    const SizedBox(height: 10),
                    _DetailSecondaryButton(
                      icon: Icons.playlist_add_rounded,
                      label: LocaleKeys.product_addToShoppingList.tr(),
                      onPressed: () => addProductNameToShoppingList(
                        context,
                        ref,
                        product.name,
                      ),
                    ),
                  ],
                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _ProductActionBar(
        isExpired: isExpired,
        onAddToShoppingList: () =>
            addProductNameToShoppingList(context, ref, product.name),
        onConsume: () async {
          await controller.consumeProduct(product.id);
          if (context.mounted) {
            final stillExists =
                ref
                    .read(inventoryProductsControllerProvider)
                    ?.any((p) => p.id == productId) ??
                false;
            if (!stillExists) context.router.maybePop();
          }
        },
        onDispose: () async {
          await controller.disposeProduct(product.id);
          if (context.mounted) context.router.maybePop();
        },
      ),
    );
  }
}

class _DetailSecondaryButton extends StatelessWidget {
  const _DetailSecondaryButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppStyles.borderRadius),
          ),
        ),
      ),
    );
  }
}

class _ProductActionBar extends StatelessWidget {
  const _ProductActionBar({
    required this.isExpired,
    required this.onAddToShoppingList,
    required this.onConsume,
    required this.onDispose,
  });

  final bool isExpired;
  final VoidCallback onAddToShoppingList;
  final VoidCallback onConsume;
  final Future<void> Function() onDispose;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            middleIndent,
            lowIndent,
            middleIndent,
            middleIndent,
          ),
          child: Row(
            children: [
              if (isExpired) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onAddToShoppingList,
                    icon: const Icon(Icons.playlist_add_rounded, size: 20),
                    label: Text(LocaleKeys.product_addToShoppingList.tr()),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppStyles.borderRadius,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ] else ...[
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onConsume,
                    icon: const Icon(Icons.restaurant_rounded, size: 20),
                    label: Text(LocaleKeys.product_consume.tr()),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppStyles.borderRadius,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => onDispose(),
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  label: Text(LocaleKeys.product_throwAway.tr()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                    minimumSize: const Size(0, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppStyles.borderRadius,
                      ),
                    ),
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

class _ProductMetaPanel extends ConsumerStatefulWidget {
  const _ProductMetaPanel({
    required this.product,
    required this.currency,
    required this.fxRate,
    required this.onUpdate,
  });

  final Product product;
  final AppCurrency currency;
  final double fxRate;
  final ValueChanged<Product> onUpdate;

  @override
  ConsumerState<_ProductMetaPanel> createState() => _ProductMetaPanelState();
}

class _ProductMetaPanelState extends ConsumerState<_ProductMetaPanel> {
  bool _saving = false;

  Color _expiryColor(int days) {
    if (days <= 0) return AppColors.danger;
    if (days <= 5) return AppColors.warning;
    return AppColors.success;
  }

  Future<void> _pickExpiryDate() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final product = widget.product;
    final date = await showDatePicker(
      context: context,
      initialDate: product.expiryDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (date == null || !mounted) return;
    if (_isSameDay(date, product.expiryDate)) return;

    setState(() => _saving = true);
    try {
      widget.onUpdate(product.copyWith(expiryDate: date));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _scanExpiryDate() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = Theme.of(context);
        return Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: belowLowIndent),
                Text(
                  LocaleKeys.product_expiryScan.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: lowestIndent),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: middleIndent),
                  child: Text(
                    LocaleKeys.product_expiryScanHint.tr(),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: belowMediumIndent),
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: Text(LocaleKeys.scan_takePhoto.tr()),
                  onTap: () => Navigator.pop(context, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: Text(LocaleKeys.scan_chooseGallery.tr()),
                  onTap: () => Navigator.pop(context, ImageSource.gallery),
                ),
                const SizedBox(height: belowLowIndent),
              ],
            ),
          ),
        );
      },
    );
    if (source == null || !mounted) return;

    final file = await picker.pickImage(
      source: source,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 90,
    );
    if (file == null || !mounted) return;

    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: belowMediumIndent),
              Text(LocaleKeys.product_expiryScanning.tr()),
            ],
          ),
        ),
      ),
    );

    try {
      final locale = context.locale.toString();
      final currency = ref.read(appCurrencyProvider).code;
      final result = await ref
          .read(expiryScanServiceProvider)
          .scanFromImagePath(
            imagePath: file.path,
            locale: locale,
            currency: currency,
          );

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      if (result == null) {
        ref.notify.error(LocaleKeys.product_expiryScanFailed.tr());
        return;
      }

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(LocaleKeys.product_expiryScanFoundTitle.tr()),
          content: Text(
            LocaleKeys.product_expiryScanFoundBody.tr(
              namedArgs: {'date': DateFormat.yMMMd(locale).format(result.date)},
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(LocaleKeys.common_cancel.tr()),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(LocaleKeys.common_save.tr()),
            ),
          ],
        ),
      );

      if (confirmed != true || !mounted) return;
      if (_isSameDay(result.date, widget.product.expiryDate)) return;

      setState(() => _saving = true);
      try {
        widget.onUpdate(widget.product.copyWith(expiryDate: result.date));
        ref.notify.success(LocaleKeys.product_expiryScanSaved.tr());
      } finally {
        if (mounted) setState(() => _saving = false);
      }
    } catch (_) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        ref.notify.error(LocaleKeys.product_expiryScanFailed.tr());
      }
    }
  }

  Future<void> _editPrice() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final product = widget.product;
    final controller = TextEditingController(
      text: _formatPriceInput(product.price),
    );

    final nextPrice = await showDialog<double>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(LocaleKeys.product_price.tr()),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: LocaleKeys.product_price.tr(),
              prefixText: '${MoneyFormat.symbol(widget.currency)} ',
            ),
            onSubmitted: (_) => _submitPriceDialog(context, controller),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(LocaleKeys.common_cancel.tr()),
            ),
            FilledButton(
              onPressed: () => _submitPriceDialog(context, controller),
              child: Text(LocaleKeys.common_save.tr()),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (nextPrice == null || !mounted) return;
    if (nextPrice == product.price) return;

    setState(() => _saving = true);
    try {
      widget.onUpdate(product.copyWith(price: nextPrice));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _submitPriceDialog(
    BuildContext context,
    TextEditingController controller,
  ) {
    final parsed = double.tryParse(controller.text.replaceAll(',', '.'));
    if (parsed == null || parsed < 0) return;
    Navigator.of(context).pop(parsed);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatPriceInput(double price) {
    if (price == price.roundToDouble()) return price.round().toString();
    return price.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final days = product.daysUntilExpiry;
    final expiryColor = _expiryColor(days);
    final dividerColor = Theme.of(
      context,
    ).colorScheme.outlineVariant.withValues(alpha: 0.35);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(
            context,
          ).colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        children: [
          _MetaRow(
            icon: Icons.calendar_today_rounded,
            label: LocaleKeys.product_expiry.tr(),
            value: formatExpiryDetail(days),
            valueColor: expiryColor,
            trailing: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: expiryColor,
                shape: BoxShape.circle,
              ),
            ),
            onTap: _saving ? null : _pickExpiryDate,
            onScanTap: _saving ? null : _scanExpiryDate,
          ),
          Divider(height: 1, color: dividerColor),
          _MetaRow(
            icon: Icons.payments_outlined,
            label: LocaleKeys.product_price.tr(),
            value: MoneyFormat.format(
              product.price,
              widget.currency,
              usdToUahRate: widget.fxRate,
            ),
            onTap: _saving ? null : _editPrice,
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.trailing,
    this.onTap,
    this.onScanTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onScanTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          if (onScanTap != null)
            IconButton(
              onPressed: onScanTap,
              tooltip: LocaleKeys.product_expiryScan.tr(),
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.document_scanner_outlined,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          if (onTap != null)
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
        ],
      ),
    );

    if (onTap == null) return row;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: row,
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: belowLowIndent,
        vertical: lowestIndent,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              productCategoryIconAsset(category),
              width: 24,
              height: 24,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Icon(
                Icons.category_rounded,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: lowestIndent),
          Text(
            productCategoryLabel(category),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
