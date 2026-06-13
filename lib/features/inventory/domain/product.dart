import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';
part 'product.g.dart';

@freezed
class Product with _$Product {
  const Product._();

  const factory Product({
    required String id,
    required String storageId,
    required String name,
    required String category,
    required DateTime expiryDate,
    required double price,
    @Default(false) bool isOpened,
    DateTime? openedAt,
    @Default(1.0) double quantity,
    String? quantityUnit,
    double? amountPerUnit,
    String? amountPerUnitUnit,
    String? unitLabel,
    double? caloriesPer100g,
    Map<String, String>? nutriments,
    String? notes,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);

  /// Adjusted expiry date: if opened, remaining time is halved.
  DateTime get adjustedExpiryDate {
    if (!isOpened) return expiryDate;
    final now = DateTime.now();
    if (expiryDate.isBefore(now)) return expiryDate;
    final remaining = expiryDate.difference(now);
    return now.add(Duration(
      milliseconds: remaining.inMilliseconds ~/ 2,
    ));
  }

  /// Days left until adjusted expiry. Negative if expired.
  int get daysUntilExpiry {
    final adjusted = adjustedExpiryDate;
    final now = DateTime.now();
    return adjusted.difference(DateTime(now.year, now.month, now.day)).inDays;
  }
}
