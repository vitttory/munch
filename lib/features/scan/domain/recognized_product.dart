import 'package:freezed_annotation/freezed_annotation.dart';

part 'recognized_product.freezed.dart';

enum ScanMode { photo, receipt }

@freezed
class RecognizedProduct with _$RecognizedProduct {
  const factory RecognizedProduct({
    required String name,
    required String category,
    @Default(1) double quantity,
    DateTime? expiryDate,
    double? price,
    @Default(0.75) double confidence,
  }) = _RecognizedProduct;
}

/// Editable row on the review screen.
class ScanReviewItem {
  ScanReviewItem({
    required this.name,
    required this.category,
    required this.expiryDate,
    required this.price,
    required this.quantity,
    required this.confidence,
    this.selected = true,
  });

  factory ScanReviewItem.fromRecognized(RecognizedProduct product) {
    final defaultExpiry = DateTime.now().add(const Duration(days: 7));
    return ScanReviewItem(
      name: product.name,
      category: product.category,
      expiryDate: product.expiryDate ?? defaultExpiry,
      price: product.price ?? 0,
      quantity: product.quantity <= 0 ? 1 : product.quantity,
      confidence: product.confidence,
    );
  }

  String name;
  String category;
  DateTime expiryDate;
  double price;
  double quantity;
  double confidence;
  bool selected;
}
