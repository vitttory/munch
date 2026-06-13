import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/shopping_list.dart';

part 'shopping_list_item_dto.freezed.dart';
part 'shopping_list_item_dto.g.dart';

@freezed
class ShoppingListItemDto with _$ShoppingListItemDto {
  const ShoppingListItemDto._();

  const factory ShoppingListItemDto({
    required String id,
    required String name,
    @JsonKey(name: 'is_checked') @Default(false) bool isChecked,
  }) = _ShoppingListItemDto;

  factory ShoppingListItemDto.fromJson(Map<String, dynamic> json) =>
      _$ShoppingListItemDtoFromJson(json);

  ShoppingListItem toDomain() =>
      ShoppingListItem(id: id, name: name, isChecked: isChecked);
}
