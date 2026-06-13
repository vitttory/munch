import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/shopping_list.dart';
import 'shopping_list_item_dto.dart';

part 'shopping_list_dto.freezed.dart';
part 'shopping_list_dto.g.dart';

@freezed
class ShoppingListDto with _$ShoppingListDto {
  const ShoppingListDto._();

  const factory ShoppingListDto({
    required String id,
    required String name,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
    @Default([]) List<ShoppingListItemDto> items,
  }) = _ShoppingListDto;

  factory ShoppingListDto.fromJson(Map<String, dynamic> json) =>
      _$ShoppingListDtoFromJson(json);

  ShoppingList toDomain() => ShoppingList(
        id: id,
        name: name,
        items: items.map((i) => i.toDomain()).toList(),
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}
