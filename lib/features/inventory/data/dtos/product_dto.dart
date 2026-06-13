import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/inventory_defaults.dart';
import '../../domain/product.dart';
import '../../domain/product_category.dart';
import 'product_expiry_date_json.dart';

part 'product_dto.freezed.dart';
part 'product_dto.g.dart';

@freezed
class ProductDto with _$ProductDto {
  const ProductDto._();

  const factory ProductDto({
    required String id,
    required String name,
    required String category,
    @JsonKey(
      name: 'expiry_date',
      fromJson: productExpiryDateFromJson,
      toJson: productExpiryDateToJson,
    )
    required DateTime expiryDate,
    required double price,
    @Default(1) double quantity,
    @JsonKey(name: 'quantity_unit') @Default('pcs') String quantityUnit,
    @JsonKey(name: 'amount_per_unit') double? amountPerUnit,
    @JsonKey(name: 'amount_per_unit_unit') String? amountPerUnitUnit,
    @JsonKey(name: 'unit_label') String? unitLabel,
    @JsonKey(name: 'is_opened') @Default(false) bool isOpened,
    @JsonKey(name: 'opened_at') DateTime? openedAt,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _ProductDto;

  factory ProductDto.fromJson(Map<String, dynamic> json) =>
      _$ProductDtoFromJson(json);

  Product toDomain() => Product(
        id: id,
        storageId: kDefaultStorageId,
        name: name,
        category: normalizeProductCategoryId(category),
        expiryDate: expiryDate,
        price: price,
        quantity: quantity,
        quantityUnit: quantityUnit,
        amountPerUnit: amountPerUnit,
        amountPerUnitUnit: amountPerUnitUnit,
        unitLabel: unitLabel,
        isOpened: isOpened,
        openedAt: openedAt,
      );
}
