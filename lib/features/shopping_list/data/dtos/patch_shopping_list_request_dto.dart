import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';

part 'patch_shopping_list_request_dto.freezed.dart';
part 'patch_shopping_list_request_dto.g.dart';

@freezed
class PatchShoppingListRequestDto
    with _$PatchShoppingListRequestDto
    implements Serializable {
  const factory PatchShoppingListRequestDto({
    @Default('') String name,
  }) = _PatchShoppingListRequestDto;

  factory PatchShoppingListRequestDto.fromJson(Map<String, dynamic> json) =>
      _$PatchShoppingListRequestDtoFromJson(json);
}
