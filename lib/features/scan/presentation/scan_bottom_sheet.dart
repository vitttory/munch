import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../generated/locale_keys.g.dart';
import '../../barcode/data/barcode_product.dart';
import '../domain/recognized_product.dart';
import 'widgets/ai_capture_panel.dart';
import 'widgets/barcode_scan_panel.dart';

enum ScanSheetTab { barcode, photo, receipt }

/// Redesigned capture sheet: barcode, AI pantry photo, or receipt.
class ScanBottomSheet extends StatefulWidget {
  const ScanBottomSheet({
    required this.onBarcodeProduct,
    required this.onAiCapture,
    required this.onClose,
    this.initialTab = ScanSheetTab.barcode,
    super.key,
  });

  final ValueChanged<BarcodeProduct> onBarcodeProduct;
  final void Function(String imagePath, ScanMode mode) onAiCapture;
  final VoidCallback onClose;
  final ScanSheetTab initialTab;

  @override
  State<ScanBottomSheet> createState() => _ScanBottomSheetState();
}

class _ScanBottomSheetState extends State<ScanBottomSheet> {
  late ScanSheetTab _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: Column(
        children: [
          const SizedBox(height: belowLowIndent),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(middleIndent, belowLowIndent, middleIndent, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    LocaleKeys.scan_title.tr(),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: widget.onClose,
                  icon: const Icon(Icons.close_rounded),
                  tooltip: LocaleKeys.barcode_close.tr(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(middleIndent, belowLowIndent, middleIndent, belowMediumIndent),
            child: SegmentedButton<ScanSheetTab>(
              segments: [
                ButtonSegment(
                  value: ScanSheetTab.barcode,
                  icon: const Icon(Icons.barcode_reader, size: 18),
                  label: Text(LocaleKeys.scan_tabBarcode.tr()),
                ),
                ButtonSegment(
                  value: ScanSheetTab.photo,
                  icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                  label: Text(LocaleKeys.scan_tabPhoto.tr()),
                ),
                ButtonSegment(
                  value: ScanSheetTab.receipt,
                  icon: const Icon(Icons.receipt_long_rounded, size: 18),
                  label: Text(LocaleKeys.scan_tabReceipt.tr()),
                ),
              ],
              selected: {_tab},
              onSelectionChanged: (value) => setState(() => _tab = value.first),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: switch (_tab) {
                ScanSheetTab.barcode => BarcodeScanPanel(
                    key: const ValueKey('barcode'),
                    onProductScanned: widget.onBarcodeProduct,
                  ),
                ScanSheetTab.photo => AiCapturePanel(
                    key: const ValueKey('photo'),
                    mode: ScanMode.photo,
                    onImagePicked: (path) =>
                        widget.onAiCapture(path, ScanMode.photo),
                  ),
                ScanSheetTab.receipt => AiCapturePanel(
                    key: const ValueKey('receipt'),
                    mode: ScanMode.receipt,
                    onImagePicked: (path) =>
                        widget.onAiCapture(path, ScanMode.receipt),
                  ),
              },
            ),
          ),
        ],
      ),
    );
  }
}
