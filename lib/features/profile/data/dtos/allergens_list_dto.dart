import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/allergen.dart';
import 'allergen_dto.dart';

part 'allergens_list_dto.freezed.dart';
part 'allergens_list_dto.g.dart';

@freezed
class AllergensListDto with _$AllergensListDto {
  const AllergensListDto._();

  const factory AllergensListDto({
    required List<AllergenDto> allergens,
  }) = _AllergensListDto;

  factory AllergensListDto.fromJson(Map<String, dynamic> json) =>
      _$AllergensListDtoFromJson(json);

  List<Allergen> toDomain() => allergens.map((dto) => dto.toDomain()).toList();
}
