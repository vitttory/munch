import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_router.dart';
import '../../../generated/locale_keys.g.dart';
import '../../scan/presentation/scan_bottom_sheet.dart';
import '../../scan/presentation/show_scan_bottom_sheet.dart';

/// Entry point for adding products: AI photo, receipt, or manual form.
Future<void> showAddProductFlow(
  BuildContext context, {
  String? storageId,
}) {
  final theme = Theme.of(context);

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) => Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            middleIndent,
            belowLowIndent,
            middleIndent,
            middleIndent,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: belowMediumIndent),
              Text(
                LocaleKeys.storage_addChooseMethod.tr(),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: belowMediumIndent),
              _AddMethodTile(
                icon: Icons.auto_awesome_rounded,
                iconColor: AppColors.primary,
                title: LocaleKeys.scan_tabPhoto.tr(),
                subtitle: LocaleKeys.storage_addAiPhotoDesc.tr(),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showScanBottomSheet(context, initialTab: ScanSheetTab.photo);
                },
              ),
              const SizedBox(height: belowLowIndent),
              _AddMethodTile(
                icon: Icons.receipt_long_rounded,
                iconColor: AppColors.warning,
                title: LocaleKeys.scan_tabReceipt.tr(),
                subtitle: LocaleKeys.storage_addReceiptDesc.tr(),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showScanBottomSheet(context, initialTab: ScanSheetTab.receipt);
                },
              ),
              const SizedBox(height: belowLowIndent),
              _AddMethodTile(
                icon: Icons.edit_note_rounded,
                iconColor: theme.colorScheme.onSurfaceVariant,
                title: LocaleKeys.storage_addManual.tr(),
                subtitle: LocaleKeys.storage_addManualDesc.tr(),
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.router.push(AddProductRoute(storageId: storageId));
                },
              ),
              const SizedBox(height: belowLowIndent),
              _AddMethodTile(
                icon: Icons.barcode_reader,
                iconColor: AppColors.success,
                title: LocaleKeys.scan_tabBarcode.tr(),
                subtitle: LocaleKeys.storage_addBarcodeDesc.tr(),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showScanBottomSheet(context, initialTab: ScanSheetTab.barcode);
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _AddMethodTile extends StatelessWidget {
  const _AddMethodTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(belowLowIndent),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: belowLowIndent),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
