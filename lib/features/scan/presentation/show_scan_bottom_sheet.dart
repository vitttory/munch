import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/router/app_router.dart';
import 'scan_bottom_sheet.dart';

/// Full-height scan sheet (barcode, AI photo, receipt).
void showScanBottomSheet(
  BuildContext context, {
  ScanSheetTab initialTab = ScanSheetTab.barcode,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ScanBottomSheet(
        initialTab: initialTab,
        onBarcodeProduct: (product) {
          Navigator.pop(sheetContext);
          context.router.push(BarcodeProductDetailRoute(product: product));
        },
        onAiCapture: (imagePath, mode) {
          Navigator.pop(sheetContext);
          context.router.push(
            ScanReviewRoute(imagePath: imagePath, mode: mode),
          );
        },
        onClose: () => Navigator.pop(sheetContext),
      ),
    ),
  );
}
