import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../generated/locale_keys.g.dart';
import '../data/providers.dart';
import '../domain/recognized_product.dart';
import '../domain/scan_repository.dart';
import 'scan_error_message.dart';
import 'scan_merge.dart';
import 'scan_review_state.dart';

class ScanReviewController extends StateNotifier<ScanReviewState> {
  ScanReviewController(
    this._repository,
    this._mode,
    this._imagePath,
    this._locale,
    this._currency,
  ) : super(const ScanReviewState(isLoading: true)) {
    _recognize();
  }

  final ScanRepository _repository;
  final ScanMode _mode;
  final String _imagePath;
  final String _locale;
  final String _currency;

  Future<void> _recognize() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final bytes = await File(_imagePath).readAsBytes();
      final mime = _mimeTypeForPath(_imagePath);
      final products = await _repository.recognizeProducts(
        imageBytes: bytes,
        mimeType: mime,
        mode: _mode,
        locale: _locale,
        currency: _currency,
      );
      if (products.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          errorKey: LocaleKeys.scan_errorNoProducts,
        );
        return;
      }
      state = state.copyWith(
        isLoading: false,
        items: mergeScanReviewItems(
          products.map(ScanReviewItem.fromRecognized).toList(),
        ),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorKey: scanErrorMessageKey(e),
      );
    }
  }

  Future<void> retry() => _recognize();

  void toggleSelected(int index, bool value) {
    final next = [...state.items];
    next[index].selected = value;
    state = state.copyWith(items: next);
  }

  void removeItem(int index) {
    final next = [...state.items]..removeAt(index);
    state = state.copyWith(items: next);
  }

  void setAllSelected(bool selected) {
    final next = [...state.items];
    for (final item in next) {
      item.selected = selected;
    }
    state = state.copyWith(items: next);
  }

  Future<int> submitSelected() async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final count = await _repository.addProductsToStorage(state.items);
      state = state.copyWith(isSubmitting: false);
      return count;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorKey: scanErrorMessageKey(e),
      );
      rethrow;
    }
  }

  String _mimeTypeForPath(String path) {
    final lower = path.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }
}

final scanReviewControllerProvider = StateNotifierProvider.autoDispose
    .family<ScanReviewController, ScanReviewState, ScanReviewArgs>(
  (ref, args) => ScanReviewController(
    ref.watch(scanRepositoryProvider),
    args.mode,
    args.imagePath,
    args.locale,
    args.currency,
  ),
);

class ScanReviewArgs {
  const ScanReviewArgs({
    required this.imagePath,
    required this.mode,
    required this.locale,
    required this.currency,
  });

  final String imagePath;
  final ScanMode mode;
  final String locale;
  final String currency;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScanReviewArgs &&
          imagePath == other.imagePath &&
          mode == other.mode &&
          locale == other.locale &&
          currency == other.currency;

  @override
  int get hashCode => Object.hash(imagePath, mode, locale, currency);
}
