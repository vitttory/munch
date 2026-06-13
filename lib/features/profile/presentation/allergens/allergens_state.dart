import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/allergen.dart';

part 'allergens_state.freezed.dart';

@freezed
class AllergensState with _$AllergensState {
  const factory AllergensState({List<Allergen>? items}) = _AllergensState;
}
