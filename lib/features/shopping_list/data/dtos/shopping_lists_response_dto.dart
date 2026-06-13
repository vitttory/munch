import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/shopping_list.dart';
import 'shopping_list_dto.dart';

part 'shopping_lists_response_dto.freezed.dart';
part 'shopping_lists_response_dto.g.dart';

@freezed
class ShoppingListsResponseDto with _$ShoppingListsResponseDto {
  const ShoppingListsResponseDto._();

  const factory ShoppingListsResponseDto({
    @Default([]) List<ShoppingListDto> lists,
  }) = _ShoppingListsResponseDto;

  factory ShoppingListsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ShoppingListsResponseDtoFromJson(json);

  List<ShoppingList> toDomain() => lists.map((l) => l.toDomain()).toList();
}
