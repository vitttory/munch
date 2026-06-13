import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../core/constants/app_spacing.dart';
import '../../inventory/presentation/providers.dart';
import '../../profile/presentation/providers.dart';
import '../../../shared/notifications/app_notification_controller.dart';
import '../../../shared/widgets/munch_glass_back_button.dart';
import '../data/barcode_product.dart';
import 'barcode_allergen_highlight.dart';

@RoutePage()
class BarcodeProductDetailScreen extends ConsumerStatefulWidget {
  const BarcodeProductDetailScreen({super.key, required this.product});

  final BarcodeProduct product;

  @override
  ConsumerState<BarcodeProductDetailScreen> createState() =>
      _BarcodeProductDetailScreenState();
}

class _BarcodeProductDetailScreenState
    extends ConsumerState<BarcodeProductDetailScreen> {
  BarcodeProduct get product => widget.product;
  bool _addingToStorage = false;

  static const _nutriscoreColors = {
    'a': Color(0xFF038141),
    'b': Color(0xFF85BB2F),
    'c': Color(0xFFFECB02),
    'd': Color(0xFFEE8100),
    'e': Color(0xFFE63E11),
  };

  Color? _nutriscoreColor(String? grade) =>
      grade != null ? _nutriscoreColors[grade.toLowerCase()] : null;

  @override
  Widget build(BuildContext context) {
    final userAllergens = ref.watch(userAllergenLabelsProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            leading: const MunchGlassBackButton(),
            flexibleSpace: FlexibleSpaceBar(
              background: _ProductImage(url: product.imageUrl),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(middleIndent, middleIndent, middleIndent, highIndent),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      height: 1.2,
                    ),
                  ),
                  if (product.brands != null && product.brands!.isNotEmpty) ...[
                    const SizedBox(height: lowestIndent),
                    Text(
                      product.brands!,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (product.nutriscoreGrade != null) ...[
                    const SizedBox(height: belowMediumIndent),
                    _NutriScoreChip(
                      grade: product.nutriscoreGrade!,
                      color: _nutriscoreColor(product.nutriscoreGrade),
                      onTap: () => context.router.push(
                            NutriScoreInfoRoute(
                              productGrade: product.nutriscoreGrade,
                            ),
                          ),
                    ),
                  ],
                  const SizedBox(height: middleIndent),
                  const Divider(height: 1),
                  const SizedBox(height: belowMediumIndent),
                  if (product.genericName != null &&
                      product.genericName!.isNotEmpty &&
                      product.genericName != product.name) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.description_outlined,
                      label: LocaleKeys.barcode_genericName.tr(),
                      value: product.genericName!,
                    ),
                  ],
                  if (product.quantity != null && product.quantity!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.scale_rounded,
                      label: LocaleKeys.barcode_quantity.tr(),
                      value: product.quantity!,
                    ),
                  ],
                  if (product.servingSize != null &&
                      product.servingSize!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.restaurant_outlined,
                      label: LocaleKeys.barcode_servingSize.tr(),
                      value: product.servingSize!,
                    ),
                  ],
                  if (product.categories != null &&
                      product.categories!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.category_outlined,
                      label: LocaleKeys.barcode_categories.tr(),
                      value: product.categories!,
                      maxLines: 3,
                    ),
                  ],
                  if (product.mainCategory != null &&
                      product.mainCategory!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.inventory_2_outlined,
                      label: LocaleKeys.barcode_mainCategory.tr(),
                      value: product.mainCategory!,
                    ),
                  ],
                  if (product.allergens != null &&
                      product.allergens!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _AllergensRow(
                      allergens: product.allergens!,
                      userAllergens: userAllergens,
                    ),
                  ],
                  if (product.ingredientsText != null &&
                      product.ingredientsText!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _IngredientsSection(
                      text: product.ingredientsText!,
                      userAllergens: userAllergens,
                    ),
                  ],
                  if (product.traces != null && product.traces!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.track_changes_outlined,
                      label: LocaleKeys.barcode_traces.tr(),
                      value: product.traces!.join(', '),
                      maxLines: 2,
                    ),
                  ],
                  if (product.additives != null &&
                      product.additives!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.science_outlined,
                      label: LocaleKeys.barcode_additives.tr(),
                      value: product.additives!.join(', '),
                      maxLines: 3,
                    ),
                  ],
                  if (product.labels != null && product.labels!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.label_outline,
                      label: LocaleKeys.barcode_labels.tr(),
                      value: product.labels!,
                      maxLines: 2,
                    ),
                  ],
                  if (product.packaging != null &&
                      product.packaging!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.inventory_outlined,
                      label: LocaleKeys.barcode_packaging.tr(),
                      value: product.packaging!,
                      maxLines: 2,
                    ),
                  ],
                  if (product.origins != null && product.origins!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.public_outlined,
                      label: LocaleKeys.barcode_origins.tr(),
                      value: product.origins!,
                      maxLines: 2,
                    ),
                  ],
                  if (product.manufacturingPlaces != null &&
                      product.manufacturingPlaces!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.factory_outlined,
                      label: LocaleKeys.barcode_manufacturingPlaces.tr(),
                      value: product.manufacturingPlaces!,
                      maxLines: 2,
                    ),
                  ],
                  if (product.countries != null &&
                      product.countries!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.flag_outlined,
                      label: LocaleKeys.barcode_countries.tr(),
                      value: product.countries!,
                      maxLines: 2,
                    ),
                  ],
                  if (product.stores != null && product.stores!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.store_outlined,
                      label: LocaleKeys.barcode_stores.tr(),
                      value: product.stores!,
                      maxLines: 2,
                    ),
                  ],
                  if (product.purchasePlaces != null &&
                      product.purchasePlaces!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.shopping_bag_outlined,
                      label: LocaleKeys.barcode_purchasePlaces.tr(),
                      value: product.purchasePlaces!,
                      maxLines: 2,
                    ),
                  ],
                  if (product.novaGroup != null &&
                      product.novaGroup!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.trending_up_outlined,
                      label: LocaleKeys.barcode_novaGroup.tr(),
                      value: '${product.novaGroup}/4',
                      mono: true,
                    ),
                  ],
                  if (product.ecoscoreGrade != null &&
                      product.ecoscoreGrade!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.eco_outlined,
                      label: LocaleKeys.barcode_ecoScore.tr(),
                      value: product.ecoscoreGrade!.toUpperCase(),
                    ),
                  ],
                  if (product.palmOilStatus != null) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.warning_amber_outlined,
                      label: LocaleKeys.barcode_palmOil.tr(),
                      value: product.palmOilStatus!,
                    ),
                  ],
                  if (product.nutriments != null &&
                      product.nutriments!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _NutrimentsSection(nutriments: product.nutriments!),
                  ],
                  if (product.productUrl != null &&
                      product.productUrl!.isNotEmpty) ...[
                    const SizedBox(height: lowIndent),
                    _InfoRow(
                      icon: Icons.link,
                      label: LocaleKeys.barcode_openFoodFacts.tr(),
                      value: product.productUrl!,
                      maxLines: 1,
                      mono: true,
                    ),
                  ],
                  const SizedBox(height: lowIndent),
                  _InfoRow(
                    icon: Icons.qr_code_2_rounded,
                    label: LocaleKeys.barcode_barcode.tr(),
                    value: product.barcode,
                    mono: true,
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: _addingToStorage
                        ? null
                        : () async {
                            setState(() => _addingToStorage = true);
                            try {
                              await ref
                                  .read(inventoryProductsControllerProvider.notifier)
                                  .create(
                                    name: product.name,
                                    category: product.inferredCategoryId(),
                                    expiryDate: DateTime.now()
                                        .add(const Duration(days: 7)),
                                    price: 0,
                                  );
                              if (!context.mounted) return;
                              ref.notify.success(
                                LocaleKeys.product_addedToStorage.tr(
                                  namedArgs: {'name': product.name},
                                ),
                              );
                              context.router.maybePop(true);
                            } finally {
                              if (mounted) {
                                setState(() => _addingToStorage = false);
                              }
                            }
                          },
                    icon: _addingToStorage
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.inventory_2_outlined),
                    label: Text(LocaleKeys.product_addToStorage.tr()),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductImage extends StatefulWidget {
  const _ProductImage({required this.url});

  final String? url;

  @override
  State<_ProductImage> createState() => _ProductImageState();
}

class _ProductImageState extends State<_ProductImage> {
  static const _shimmerMinDuration = Duration(milliseconds: 600);
  static const _baseColor = Color(0xFF9E9E9E); // grey[500]
  static const _highlightColor = Color(0xFFE0E0E0); // grey[200]

  bool _shimmerExpired = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(_shimmerMinDuration, () {
      if (mounted) setState(() => _shimmerExpired = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.url == null || widget.url!.isEmpty) {
      return ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            size: 80,
            color: Theme.of(context)
                .colorScheme
                .onSurfaceVariant
                .withValues(alpha: 0.5),
          ),
        ),
      );
    }
    return Image.network(
      widget.url!,
      fit: BoxFit.cover,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (frame != null && _shimmerExpired) return child;
        return _showShimmer();
      },
      errorBuilder: (_, __, ___) => ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Center(
          child: Icon(
            Icons.broken_image_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _showShimmer() {
    return SizedBox.expand(
      child: Shimmer.fromColors(
        baseColor: _baseColor,
        highlightColor: _highlightColor,
        period: const Duration(milliseconds: 1000),
        child: Container(color: _baseColor),
      ),
    );
  }
}

class _NutriScoreChip extends StatelessWidget {
  const _NutriScoreChip({
    required this.grade,
    required this.color,
    required this.onTap,
  });

  final String grade;
  final Color? color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: color?.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  color?.withValues(alpha: 0.5) ??
                  Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${LocaleKeys.barcode_nutriscore.tr()} ${grade.toUpperCase()}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: lowestIndent),
              Icon(
                Icons.info_outline_rounded,
                size: 20,
                color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NutrimentsSection extends StatelessWidget {
  const _NutrimentsSection({required this.nutriments});

  final Map<String, String> nutriments;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.pie_chart,
          size: 22,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: lowIndent),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LocaleKeys.barcode_nutritionPer100g.tr(),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: lowestIndent),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: nutriments.entries.map((e) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${e.key}: ${e.value}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IngredientsSection extends StatelessWidget {
  const _IngredientsSection({
    required this.text,
    required this.userAllergens,
  });

  final String text;
  final Set<String> userAllergens;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasMatch = textContainsUserAllergens(text, userAllergens);
    final baseStyle = theme.textTheme.bodyLarge!;
    final highlightStyle = baseStyle.copyWith(
      color: colorScheme.error,
      fontWeight: FontWeight.w700,
      backgroundColor: colorScheme.errorContainer.withValues(alpha: 0.35),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          hasMatch ? Icons.warning_amber_rounded : Icons.eco_outlined,
          size: 22,
          color: hasMatch ? colorScheme.error : colorScheme.primary,
        ),
        const SizedBox(width: lowIndent),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LocaleKeys.barcode_ingredients.tr(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: lowestIndent),
              RichText(
                text: TextSpan(
                  style: baseStyle,
                  children: buildAllergenHighlightedSpans(
                    text: text,
                    userAllergens: userAllergens,
                    baseStyle: baseStyle,
                    highlightStyle: highlightStyle,
                  ),
                ),
                maxLines: 8,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AllergensRow extends StatelessWidget {
  const _AllergensRow({
    required this.allergens,
    required this.userAllergens,
  });

  final List<String> allergens;
  final Set<String> userAllergens;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final matching = allergens.where((a) {
      final al = a.toLowerCase();
      return userAllergens.any((u) => al.contains(u) || u.contains(al));
    }).toSet();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          matching.isNotEmpty ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
          size: 22,
          color: matching.isNotEmpty ? colorScheme.error : colorScheme.primary,
        ),
        const SizedBox(width: lowIndent),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LocaleKeys.barcode_allergens.tr(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: lowestIndent),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: allergens.map((a) {
                  final isMatch = matching.contains(a);
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isMatch
                          ? colorScheme.errorContainer
                          : colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                      border: isMatch
                          ? Border.all(color: colorScheme.error, width: 1)
                          : null,
                    ),
                    child: Text(
                      a,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: isMatch ? FontWeight.w600 : null,
                        color: isMatch ? colorScheme.error : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.maxLines = 1,
    this.mono = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final int maxLines;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: lowIndent),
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
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontFamily: mono ? 'monospace' : null,
                  fontSize: mono ? 13 : null,
                ),
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
