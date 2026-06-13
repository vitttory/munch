import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../domain/recognized_product.dart';

class AiCapturePanel extends StatelessWidget {
  const AiCapturePanel({
    required this.mode,
    required this.onImagePicked,
    super.key,
  });

  final ScanMode mode;
  final ValueChanged<String> onImagePicked;

  Future<void> _pick(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 85,
    );
    if (file != null) {
      onImagePicked(file.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isReceipt = mode == ScanMode.receipt;
    final title = isReceipt
        ? LocaleKeys.scan_receiptTitle.tr()
        : LocaleKeys.scan_photoTitle.tr();
    final subtitle = isReceipt
        ? LocaleKeys.scan_receiptSubtitle.tr()
        : LocaleKeys.scan_photoSubtitle.tr();
    final icon = isReceipt ? Icons.receipt_long_rounded : Icons.kitchen_rounded;

    return Padding(
      padding: const EdgeInsets.fromLTRB(middleIndent, lowIndent, middleIndent, middleIndent),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.12),
                    AppColors.success.withValues(alpha: 0.08),
                  ],
                ),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: Icon(icon, size: 40, color: AppColors.primary),
                  ),
                  const SizedBox(height: belowMediumIndent),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: belowLowIndent),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: middleIndent),
                    child: Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: belowMediumIndent),
          FilledButton.icon(
            onPressed: () => _pick(context, ImageSource.camera),
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(LocaleKeys.scan_takePhoto.tr()),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          const SizedBox(height: belowLowIndent),
          OutlinedButton.icon(
            onPressed: () => _pick(context, ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(LocaleKeys.scan_chooseGallery.tr()),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
