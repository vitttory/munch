import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_spacing.dart';
import '../domain/inventory_defaults.dart';
import '../domain/product.dart';
import '../domain/product_category.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../shared/money/currency_provider.dart';
import '../../../shared/money/money_format.dart';
import '../../../shared/notifications/app_notification_controller.dart';
import '../../../shared/widgets/keyboard_dismiss_on_tap.dart';
import 'providers.dart';
import 'widgets/product_category_chip.dart';
import 'widgets/product_quantity_editor.dart';

@RoutePage()
class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key, this.storageId});

  /// Reserved for future per-location storage; API uses a single user pantry for now.
  final String? storageId;

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _nameFocus = FocusNode();
  final _priceFocus = FocusNode();
  String? _selectedCategory;
  DateTime _expiryDate = DateTime.now().add(const Duration(days: 7));
  bool _submitting = false;
  late Product _quantityDraft;

  @override
  void initState() {
    super.initState();
    _quantityDraft = _buildQuantityDraft();
    _nameController.addListener(_syncQuantityDraftMeta);
  }

  @override
  void dispose() {
    _nameController.removeListener(_syncQuantityDraftMeta);
    _nameController.dispose();
    _priceController.dispose();
    _nameFocus.dispose();
    _priceFocus.dispose();
    super.dispose();
  }

  Product _buildQuantityDraft() {
    return Product(
      id: 'draft',
      storageId: widget.storageId ?? kDefaultStorageId,
      name: _nameController.text.trim(),
      category: _selectedCategory ?? 'produce',
      expiryDate: _expiryDate,
      price: 0,
    );
  }

  void _syncQuantityDraftMeta() {
    setState(() {
      _quantityDraft = _quantityDraft.copyWith(
        name: _nameController.text.trim(),
        category: _selectedCategory ?? _quantityDraft.category,
        expiryDate: _expiryDate,
      );
    });
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    if (_selectedCategory == null) {
      ref.notify.error(LocaleKeys.product_selectCategory.tr());
      return;
    }

    setState(() => _submitting = true);
    try {
      await ref.read(inventoryProductsControllerProvider.notifier).create(
            name: name,
            category: _selectedCategory!,
            expiryDate: _expiryDate,
            price: double.tryParse(_priceController.text) ?? 0,
            quantity: _quantityDraft.quantity,
            quantityUnit: _quantityDraft.quantityUnit ?? 'pcs',
            amountPerUnit: _quantityDraft.amountPerUnit,
            amountPerUnitUnit: _quantityDraft.amountPerUnitUnit,
            unitLabel: _quantityDraft.unitLabel,
          );
      if (mounted) context.router.maybePop();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = productCategoryIdsSortedByLabel();
    final currency = ref.watch(appCurrencyProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.router.maybePop(),
        ),
        title: Text(LocaleKeys.product_newProduct.tr()),
      ),
      body: KeyboardDismissOnTap(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(
            middleIndent,
            lowIndent,
            middleIndent,
            middleIndent,
          ),
          children: [
            TextField(
              controller: _nameController,
              focusNode: _nameFocus,
              decoration: InputDecoration(
                labelText: LocaleKeys.product_name.tr(),
              ),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofocus: true,
              enabled: !_submitting,
              onSubmitted: (_) => _priceFocus.requestFocus(),
            ),
            const SizedBox(height: belowHighIndent),
            Text(
              LocaleKeys.product_category.tr(),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: belowLowIndent),
            Wrap(
              spacing: belowLowIndent,
              runSpacing: belowLowIndent,
              children: [
                for (final categoryId in categories)
                  ProductCategoryChip(
                    label: productCategoryLabel(categoryId),
                    selected: _selectedCategory == categoryId,
                    onTap: _submitting
                        ? () {}
                        : () {
                            FocusManager.instance.primaryFocus?.unfocus();
                            setState(() {
                              _selectedCategory =
                                  _selectedCategory == categoryId
                                      ? null
                                      : categoryId;
                              _syncQuantityDraftMeta();
                            });
                          },
                  ),
              ],
            ),
            const SizedBox(height: belowHighIndent),
            ProductQuantityEditor(
              product: _quantityDraft,
              onUpdate: (product) => setState(() => _quantityDraft = product),
            ),
            const SizedBox(height: belowHighIndent),
            TextField(
              controller: _priceController,
              focusNode: _priceFocus,
              decoration: InputDecoration(
                labelText: LocaleKeys.product_price.tr(),
                prefixText: '${MoneyFormat.symbol(currency)} ',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              enabled: !_submitting,
              onSubmitted: (_) => _priceFocus.unfocus(),
            ),
            const SizedBox(height: lowIndent),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(LocaleKeys.product_expiryDate.tr()),
              subtitle: Text(
                DateFormat.yMMMd(context.locale.toString()).format(_expiryDate),
              ),
              trailing: const Icon(Icons.calendar_today_rounded),
              onTap: _submitting
                  ? null
                  : () async {
                      FocusManager.instance.primaryFocus?.unfocus();
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _expiryDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 3650)),
                      );
                      if (date != null) {
                        setState(() => _expiryDate = date);
                        _syncQuantityDraftMeta();
                      }
                    },
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(middleIndent),
          child: FilledButton(
            onPressed: _submitting ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: _submitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(LocaleKeys.common_add.tr()),
          ),
        ),
      ),
    );
  }
}
