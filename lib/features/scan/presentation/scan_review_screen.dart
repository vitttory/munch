import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../shared/money/app_currency.dart';
import '../../../shared/money/currency_provider.dart';
import '../../../shared/money/exchange_rate_provider.dart';
import '../../../shared/money/money_format.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../generated/locale_keys.g.dart';
import '../../inventory/domain/product_category.dart';
import '../../inventory/presentation/providers.dart';
import '../../../shared/notifications/app_notification_controller.dart';
import '../../../shared/widgets/munch_animated_progress_loader.dart';
import '../../../shared/widgets/munch_loader.dart';
import '../domain/recognized_product.dart';
import 'scan_review_controller.dart';

@RoutePage()
class ScanReviewScreen extends ConsumerWidget {
  const ScanReviewScreen({
    required this.imagePath,
    required this.mode,
    super.key,
  });

  final String imagePath;
  final ScanMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = context.locale.languageCode;
    final currency = ref.watch(appCurrencyProvider);
    final fxRate = readUsdUahRate(ref);
    final args = ScanReviewArgs(
      imagePath: imagePath,
      mode: mode,
      locale: locale,
      currency: currency.code,
    );
    final state = ref.watch(scanReviewControllerProvider(args));
    final controller = ref.read(scanReviewControllerProvider(args).notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.scan_reviewTitle.tr()),
        actions: [
          if (!state.isLoading && state.errorKey == null && state.items.isNotEmpty)
            TextButton(
              onPressed: state.isSubmitting
                  ? null
                  : () {
                      final allSelected = state.items.every((e) => e.selected);
                      controller.setAllSelected(!allSelected);
                    },
              child: Text(
                state.items.every((e) => e.selected)
                    ? LocaleKeys.scan_deselectAll.tr()
                    : LocaleKeys.scan_selectAll.tr(),
              ),
            ),
        ],
      ),
      body: state.isLoading
          ? MunchPhotoAnalysisLoader(
              image: Image.file(
                File(imagePath),
                fit: BoxFit.cover,
              ),
              title: LocaleKeys.scan_analyzing.tr(),
            )
          : state.errorKey != null
              ? _ErrorBody(messageKey: state.errorKey!, onRetry: controller.retry)
              : state.items.isEmpty
                  ? _ErrorBody(
                      messageKey: LocaleKeys.scan_emptyList,
                      onRetry: controller.retry,
                    )
                  : Column(
                  children: [
                    SizedBox(
                      height: 140,
                      width: double.infinity,
                      child: Image.file(File(imagePath), fit: BoxFit.cover),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          middleIndent,
                          belowMediumIndent,
                          middleIndent,
                          middleIndent,
                        ),
                        itemCount: state.items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: belowLowIndent),
                        itemBuilder: (context, index) {
                          final item = state.items[index];
                          return _ReviewItemCard(
                            item: item,
                            index: index,
                            currency: currency,
                            fxRate: fxRate,
                            onToggle: (v) => controller.toggleSelected(index, v),
                            onRemove: () => controller.removeItem(index),
                          );
                        },
                      ),
                    ),
                  ],
                ),
      bottomNavigationBar: state.isLoading || state.errorKey != null || state.items.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(middleIndent, 0, middleIndent, middleIndent),
                child: FilledButton(
                  onPressed: state.isSubmitting || state.selectedCount == 0
                      ? null
                      : () async {
                          try {
                            final count = await controller.submitSelected();
                            if (!context.mounted) return;
                            ref.invalidate(inventoryProductsControllerProvider);
                            ref.notify.success(
                              LocaleKeys.scan_addedCount.tr(
                                namedArgs: {'count': '$count'},
                              ),
                            );
                            context.router.maybePop(true);
                          } catch (_) {}
                        },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: state.isSubmitting
                      ? const MunchLoader(size: 24, strokeWidth: 2, color: Colors.white)
                      : Text(
                          LocaleKeys.scan_addSelected.tr(
                            namedArgs: {'count': '${state.selectedCount}'},
                          ),
                        ),
                ),
              ),
            ),
    );
  }
}

class _ReviewItemCard extends StatelessWidget {
  const _ReviewItemCard({
    required this.item,
    required this.index,
    required this.currency,
    required this.fxRate,
    required this.onToggle,
    required this.onRemove,
  });

  final ScanReviewItem item;
  final int index;
  final AppCurrency currency;
  final double fxRate;
  final ValueChanged<bool> onToggle;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lowConfidence = item.confidence < 0.7;

    return Material(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => onToggle(!item.selected),
        child: Padding(
          padding: const EdgeInsets.all(belowLowIndent),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(value: item.selected, onChanged: (v) => onToggle(v ?? false)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (item.quantity > 1) ...[
                      const SizedBox(height: 4),
                      Text(
                        LocaleKeys.scan_quantityLabel.tr(
                          namedArgs: {
                            'count': item.quantity == item.quantity.roundToDouble()
                                ? '${item.quantity.toInt()}'
                                : item.quantity.toStringAsFixed(1),
                          },
                        ),
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        productCategoryLabel(item.category),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      LocaleKeys.scan_expiryLabel.tr(
                        namedArgs: {
                          'date': DateFormat.yMMMd(context.locale.toString())
                              .format(item.expiryDate),
                        },
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (item.price > 0)
                      Text(
                        LocaleKeys.scan_priceLabel.tr(
                          namedArgs: {
                            'price': MoneyFormat.formatProductCompact(
                              item.price,
                              currency,
                              usdToUahRate: fxRate,
                            ),
                          },
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    if (lowConfidence)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          LocaleKeys.scan_lowConfidence.tr(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, size: 20),
                tooltip: LocaleKeys.scan_removeItem.tr(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.messageKey, required this.onRetry});

  final String messageKey;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(middleIndent),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome_outlined, size: 48, color: AppColors.warning),
            const SizedBox(height: lowIndent),
            Text(messageKey.tr(), textAlign: TextAlign.center),
            const SizedBox(height: lowIndent),
            FilledButton(
              onPressed: onRetry,
              child: Text(LocaleKeys.scan_tryAgain.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
