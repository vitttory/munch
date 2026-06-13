import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';

part 'create_shopping_list_item_request_dto.freezed.dart';
part 'create_shopping_list_item_request_dto.g.dart';

@freezed
class CreateShoppingListItemRequestDto
    with _$CreateShoppingListItemRequestDto
    implements Serializable {
  const factory CreateShoppingListItemRequestDto({
    required String name,
  }) = _CreateShoppingListItemRequestDto;

  factory CreateShoppingListItemRequestDto.fromJson(Map<String, dynamic> json) =>
      _$CreateShoppingListItemRequestDtoFromJson(json);
}
