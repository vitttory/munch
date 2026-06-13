import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';

part 'patch_user_request_dto.freezed.dart';
part 'patch_user_request_dto.g.dart';

@freezed
class PatchUserRequestDto with _$PatchUserRequestDto implements Serializable {
  const factory PatchUserRequestDto({
    required String currency,
  }) = _PatchUserRequestDto;

  factory PatchUserRequestDto.fromJson(Map<String, dynamic> json) =>
      _$PatchUserRequestDtoFromJson(json);
}
