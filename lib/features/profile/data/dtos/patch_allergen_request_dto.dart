import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../shared/network/serializable.dart';

part 'patch_allergen_request_dto.freezed.dart';
part 'patch_allergen_request_dto.g.dart';

@freezed
class PatchAllergenRequestDto
    with _$PatchAllergenRequestDto
    implements Serializable {
  const factory PatchAllergenRequestDto({
    required int id,
    required bool selected,
  }) = _PatchAllergenRequestDto;

  factory PatchAllergenRequestDto.fromJson(Map<String, dynamic> json) =>
      _$PatchAllergenRequestDtoFromJson(json);
}
