import '../domain/recognized_product.dart';

class ScanReviewState {
  const ScanReviewState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorKey,
    this.items = const [],
  });

  final bool isLoading;
  final bool isSubmitting;
  final String? errorKey;
  final List<ScanReviewItem> items;

  int get selectedCount => items.where((item) => item.selected).length;

  ScanReviewState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? errorKey,
    List<ScanReviewItem>? items,
    bool clearError = false,
  }) {
    return ScanReviewState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
      items: items ?? this.items,
    );
  }
}
