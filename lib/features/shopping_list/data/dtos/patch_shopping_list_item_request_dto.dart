import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';

part 'patch_shopping_list_item_request_dto.freezed.dart';
part 'patch_shopping_list_item_request_dto.g.dart';

@freezed
class PatchShoppingListItemRequestDto
    with _$PatchShoppingListItemRequestDto
    implements Serializable {
  const factory PatchShoppingListItemRequestDto({
    String? name,
    @JsonKey(name: 'is_checked') bool? isChecked,
  }) = _PatchShoppingListItemRequestDto;

  factory PatchShoppingListItemRequestDto.fromJson(Map<String, dynamic> json) =>
      _$PatchShoppingListItemRequestDtoFromJson(json);
}
