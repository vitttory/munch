import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/allergen.dart';

part 'allergen_dto.freezed.dart';
part 'allergen_dto.g.dart';

@freezed
class AllergenDto with _$AllergenDto {
  const AllergenDto._();

  const factory AllergenDto({
    required int id,
    required String slug,
    @Default(false) bool selected,
  }) = _AllergenDto;

  factory AllergenDto.fromJson(Map<String, dynamic> json) =>
      _$AllergenDtoFromJson(json);

  Allergen toDomain() => Allergen(id: id, slug: slug, selected: selected);
}
