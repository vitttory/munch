import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:vibration/vibration.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../generated/locale_keys.g.dart';
import '../../../../shared/widgets/munch_loader.dart';
import '../../../barcode/data/barcode_product.dart';
import '../../../barcode/data/barcode_product_service.dart';

class BarcodeScanPanel extends StatefulWidget {
  const BarcodeScanPanel({required this.onProductScanned, super.key});

  final ValueChanged<BarcodeProduct> onProductScanned;

  @override
  State<BarcodeScanPanel> createState() => _BarcodeScanPanelState();
}

class _BarcodeScanPanelState extends State<BarcodeScanPanel> {
  String? _scannedBarcode;
  bool _loading = false;
  String? _error;

  Future<void> _fetchProduct(String barcode) async {
    if (_scannedBarcode == barcode) return;
    setState(() {
      _scannedBarcode = barcode;
      _loading = true;
      _error = null;
    });
    if (await Vibration.hasVibrator() == true) {
      Vibration.vibrate(duration: 100);
    }

    final product = await BarcodeProductService.fetchByBarcode(barcode);

    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = product == null ? LocaleKeys.barcode_productNotFound.tr() : null;
    });
    if (product != null) {
      widget.onProductScanned(product);
    }
  }

  void _rescan() {
    setState(() {
      _scannedBarcode = null;
      _error = null;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(middleIndent, 0, middleIndent, lowIndent),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _BarcodeCameraView(
                    onBarcodeDetected: _fetchProduct,
                    enabled: !_loading,
                  ),
                  if (_loading)
                    ColoredBox(
                      color: Colors.black.withValues(alpha: 0.45),
                      child: const Center(
                        child: MunchLoader(
                          size: middleIndent,
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(middleIndent, 0, middleIndent, middleIndent),
          child: _StatusBanner(
            error: _error,
            loading: _loading,
            onRetry: _rescan,
            hint: LocaleKeys.scan_barcodeHint.tr(),
          ),
        ),
      ],
    );
  }
}

class _BarcodeCameraView extends StatefulWidget {
  const _BarcodeCameraView({
    required this.onBarcodeDetected,
    required this.enabled,
  });

  final ValueChanged<String> onBarcodeDetected;
  final bool enabled;

  @override
  State<_BarcodeCameraView> createState() => _BarcodeCameraViewState();
}

class _BarcodeCameraViewState extends State<_BarcodeCameraView> {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (!widget.enabled) return;
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code != null && code.isNotEmpty) {
      widget.onBarcodeDetected(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MobileScanner(
      controller: _controller,
      onDetect: _onDetect,
      errorBuilder: (context, error) => _CameraMessage(
        icon: Icons.camera_alt_outlined,
        message: error.errorDetails?.message ?? LocaleKeys.barcode_cameraError.tr(),
      ),
      placeholderBuilder: (context) => _CameraMessage(
        icon: Icons.hourglass_top_rounded,
        message: LocaleKeys.barcode_startingCamera.tr(),
        showLoader: true,
      ),
    );
  }
}

class _CameraMessage extends StatelessWidget {
  const _CameraMessage({
    required this.icon,
    required this.message,
    this.showLoader = false,
  });

  final IconData icon;
  final String message;
  final bool showLoader;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(middleIndent),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showLoader)
                const MunchLoader(size: middleIndent, strokeWidth: 2, color: Colors.white70)
              else
                Icon(icon, size: 48, color: Colors.white70),
              const SizedBox(height: lowIndent),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({
    required this.error,
    required this.loading,
    required this.onRetry,
    required this.hint,
  });

  final String? error;
  final bool loading;
  final VoidCallback onRetry;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (error != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(belowLowIndent),
        decoration: BoxDecoration(
          color: AppColors.danger.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.danger.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.danger, size: 20),
            const SizedBox(width: belowLowIndent),
            Expanded(
              child: Text(error!, style: theme.textTheme.bodySmall),
            ),
            TextButton(onPressed: onRetry, child: Text(LocaleKeys.barcode_tryAgain.tr())),
          ],
        ),
      );
    }
    if (loading) return const SizedBox.shrink();
    return Text(
      hint,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

extension<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
