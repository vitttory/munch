import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_styles.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../domain/product.dart';
import '../../domain/product_quantity_format.dart';

/// Quantity editor: stepper for pieces, numeric field + quick steps for g/ml.
class ProductQuantityEditor extends StatefulWidget {
  const ProductQuantityEditor({
    super.key,
    required this.product,
    required this.onUpdate,
  });

  final Product product;
  final ValueChanged<Product> onUpdate;

  @override
  State<ProductQuantityEditor> createState() => _ProductQuantityEditorState();
}

class _ProductQuantityEditorState extends State<ProductQuantityEditor> {
  late TextEditingController _weightController;
  late Product _product;

  bool get _isPcs =>
      (_product.quantityUnit?.toLowerCase() ?? 'pcs') == 'pcs';

  bool get _isWeight =>
      _product.quantityUnit == 'g' || _product.quantityUnit == 'ml';

  bool get _hasAmountPerUnit =>
      _product.amountPerUnit != null &&
      _product.amountPerUnit! > 0 &&
      (_product.amountPerUnitUnit == 'g' ||
          _product.amountPerUnitUnit == 'ml');

  @override
  void initState() {
    super.initState();
    _product = widget.product;
    _weightController = TextEditingController(
      text: _isWeight ? _formatQty(_product.quantity) : '',
    );
  }

  @override
  void didUpdateWidget(covariant ProductQuantityEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id ||
        oldWidget.product.quantity != widget.product.quantity ||
        oldWidget.product.quantityUnit != widget.product.quantityUnit) {
      _product = widget.product;
      if (_isWeight &&
          _weightController.text != _formatQty(_product.quantity)) {
        _weightController.text = _formatQty(_product.quantity);
      }
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  void _apply(Product next) {
    _product = next;
    widget.onUpdate(next);
  }

  void _commitWeightInput() {
    final parsed = _parseWeight(_weightController.text);
    if (parsed == null || parsed <= 0) {
      _weightController.text = _formatQty(_product.quantity);
      return;
    }
    if (parsed != _product.quantity) {
      _apply(_product.copyWith(quantity: parsed));
    }
  }

  double? _parseWeight(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    return double.tryParse(normalized);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withValues(alpha: 0.45),
        borderRadius: AppStyles.cardBorderRadius,
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_isPcs && _hasAmountPerUnit)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                _formatTotal(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          SizedBox(
            height: _isWeight ? 118 : 52,
            child: _isWeight ? _buildWeightEditor(context) : _buildPiecesEditor(context),
          ),
          Align(
            alignment: Alignment.center,
            child: TextButton.icon(
              onPressed: () => _showUnitSheet(context),
              icon: Icon(
                _isPcs && _hasAmountPerUnit
                    ? Icons.edit_outlined
                    : Icons.tune_rounded,
                size: 18,
              ),
              label: Text(_unitButtonLabel()),
            ),
          ),
        ],
      ),
    );
  }

  String _unitButtonLabel() {
    if (_isPcs && _hasAmountPerUnit) {
      return '${LocaleKeys.product_editUnit.tr()} (${_product.unitLabel ?? LocaleKeys.product_pieces.tr()})';
    }
    if (_isPcs) return LocaleKeys.product_setAmountPerUnit.tr();
    return LocaleKeys.product_changeUnitType.tr();
  }

  Widget _buildWeightEditor(BuildContext context) {
    final unit = _product.quantityUnit!;
    final steps = unit == 'ml'
        ? const [50.0, 100.0, 250.0]
        : const [10.0, 50.0, 100.0];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 52,
          child: TextField(
            controller: _weightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
            ],
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              hintText: unit == 'ml' ? '500' : '250',
              suffixText: unit,
              suffixStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
              filled: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onSubmitted: (_) => _commitWeightInput(),
            onEditingComplete: _commitWeightInput,
            onTapOutside: (_) => _commitWeightInput(),
          ),
        ),
        const Spacer(),
        Row(
          children: [
            for (final step in steps)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _QuickStepChip(
                    label: '-${_formatStep(step)}',
                    compact: true,
                    onTap: () => _adjustWeight(-step),
                  ),
                ),
              ),
            for (final step in steps)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _QuickStepChip(
                    label: '+${_formatStep(step)}',
                    compact: true,
                    onTap: () => _adjustWeight(step),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildPiecesEditor(BuildContext context) {
    final display = _piecesDisplay();
    final qtyStyle = Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        );

    return Row(
      children: [
        Expanded(
          child: Text(
            LocaleKeys.product_quantity.tr(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        _QuantityButton(
          icon: Icons.remove_rounded,
          onPressed: _product.quantity > 1
              ? () => _apply(
                    _product.copyWith(quantity: _product.quantity - 1),
                  )
              : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            display,
            style: qtyStyle,
          ),
        ),
        _QuantityButton(
          icon: Icons.add_rounded,
          onPressed: () => _apply(
            _product.copyWith(quantity: _product.quantity + 1),
          ),
        ),
      ],
    );
  }

  String _piecesDisplay() {
    final label = _product.unitLabel?.trim();
    if (label != null && label.isNotEmpty) {
      return '${_formatQty(_product.quantity)} $label';
    }
    return formatProductQuantity(_product);
  }

  void _adjustWeight(double delta) {
    _commitWeightInput();
    final next = (_product.quantity + delta).clamp(1.0, 999999.0);
    _weightController.text = _formatQty(next);
    _apply(_product.copyWith(quantity: next));
  }

  String _formatTotal() {
    final amt = _product.amountPerUnit!;
    final qty = _product.quantity;
    final total = amt * qty;
    final u = _product.amountPerUnitUnit == 'ml' ? 'ml' : 'g';
    return '${_formatAmount(amt)} $u × ${_formatQty(qty)} = ${_formatAmount(total)} $u';
  }

  void _showUnitSheet(BuildContext context) {
    final amountController = TextEditingController(
      text: _product.amountPerUnit?.toString() ?? '',
    );
    final unitLabelController = TextEditingController(
      text: _product.unitLabel ?? '',
    );
    final weightController = TextEditingController(
      text: _isWeight ? _formatQty(_product.quantity) : '',
    );
    var amountUnit = _product.amountPerUnitUnit ?? 'g';
    var quantityUnit = _product.quantityUnit ?? 'pcs';
    if (quantityUnit != 'pcs' && quantityUnit != 'g' && quantityUnit != 'ml') {
      quantityUnit = 'pcs';
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    LocaleKeys.product_unitAndAmount.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    LocaleKeys.product_unitAmountExplanation.tr(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'pcs',
                        label: Text(LocaleKeys.product_pieces.tr()),
                      ),
                      const ButtonSegment(value: 'g', label: Text('g')),
                      const ButtonSegment(value: 'ml', label: Text('ml')),
                    ],
                    selected: {quantityUnit},
                    onSelectionChanged: (s) =>
                        setSheetState(() => quantityUnit = s.first),
                  ),
                  if (quantityUnit == 'pcs') ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: amountController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: LocaleKeys.product_amountPerItem.tr(),
                              hintText: '340',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(value: 'g', label: Text('g')),
                              ButtonSegment(value: 'ml', label: Text('ml')),
                            ],
                            selected: {amountUnit},
                            onSelectionChanged: (s) =>
                                setSheetState(() => amountUnit = s.first),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: unitLabelController,
                      decoration: InputDecoration(
                        hintText: LocaleKeys.product_unitLabelPlaceholder.tr(),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        labelText: LocaleKeys.product_unitLabel.tr(),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 16),
                    TextField(
                      controller: weightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: LocaleKeys.product_totalAmount.tr(),
                        hintText: quantityUnit == 'ml' ? '500' : '250',
                        suffixText: quantityUnit,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      if (_product.amountPerUnit != null && quantityUnit == 'pcs')
                        TextButton(
                          onPressed: () {
                            _apply(_product.copyWith(
                              amountPerUnit: null,
                              amountPerUnitUnit: null,
                              unitLabel: null,
                            ));
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: Text(LocaleKeys.product_remove.tr()),
                        ),
                      const Spacer(),
                      FilledButton(
                        onPressed: () {
                          if (quantityUnit == 'g' || quantityUnit == 'ml') {
                            final parsed = double.tryParse(
                              weightController.text.trim().replaceAll(',', '.'),
                            );
                            final defaultAmount = quantityUnit == 'ml' ? 500.0 : 250.0;
                            _apply(_product.copyWith(
                              quantityUnit: quantityUnit,
                              quantity: parsed != null && parsed > 0
                                  ? parsed
                                  : defaultAmount,
                              amountPerUnit: null,
                              amountPerUnitUnit: null,
                              unitLabel: null,
                            ));
                            if (ctx.mounted) Navigator.pop(ctx);
                            return;
                          }

                          final amt = double.tryParse(amountController.text);
                          if (amt != null && amt > 0) {
                            _apply(_product.copyWith(
                              quantityUnit: 'pcs',
                              quantity: 1,
                              amountPerUnit: amt,
                              amountPerUnitUnit: amountUnit,
                              unitLabel: unitLabelController.text.trim().isEmpty
                                  ? null
                                  : unitLabelController.text.trim(),
                            ));
                            if (ctx.mounted) Navigator.pop(ctx);
                          }
                        },
                        child: Text(LocaleKeys.common_save.tr()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatQty(double qty) {
    if (qty == qty.roundToDouble()) return qty.round().toString();
    return qty.toStringAsFixed(qty >= 10 ? 0 : 1);
  }

  String _formatAmount(double v) {
    if (v == v.roundToDouble()) return v.round().toString();
    return v.toStringAsFixed(v >= 10 ? 0 : 1);
  }

  String _formatStep(double step) {
    if (step == step.roundToDouble()) return step.round().toString();
    return step.toStringAsFixed(0);
  }
}

class _QuickStepChip extends StatelessWidget {
  const _QuickStepChip({
    required this.label,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 0 : 14,
            vertical: compact ? 10 : 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onPressed != null
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context)
              .colorScheme
              .onSurfaceVariant
              .withValues(alpha: 0.25),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            size: 22,
            color: onPressed != null
                ? Theme.of(context).colorScheme.onPrimary
                : Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withValues(alpha: 0.5),
          ),
        ),
      ),
    );
  }
}
