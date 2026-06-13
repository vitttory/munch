import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';

part 'create_shopping_list_request_dto.freezed.dart';
part 'create_shopping_list_request_dto.g.dart';

@freezed
class CreateShoppingListRequestDto
    with _$CreateShoppingListRequestDto
    implements Serializable {
  const factory CreateShoppingListRequestDto({
    @Default('') String name,
  }) = _CreateShoppingListRequestDto;

  factory CreateShoppingListRequestDto.fromJson(Map<String, dynamic> json) =>
      _$CreateShoppingListRequestDtoFromJson(json);
}
