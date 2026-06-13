import 'dart:async';

import '../../../shared/network/cancelable.dart';
import '../../../shared/network/exceptions/canceled_exception.dart';
import '../../../shared/network/http_data_source.dart';
import '../domain/allergen.dart';
import '../domain/allergens_repository.dart';
import 'dtos/allergens_list_dto.dart';
import 'dtos/patch_allergen_request_dto.dart';
import 'rest/constants.dart';

class AllergensRepositoryImpl implements AllergensRepository {
  AllergensRepositoryImpl(this._api, this._cancelable);

  final HttpDataSource _api;
  final Cancelable _cancelable;
  final _updates = StreamController<List<Allergen>>.broadcast();

  @override
  Stream<List<Allergen>> watchAllergens([
    Stream<dynamic>? cancellation,
  ]) async* {
    try {
      yield await _fetch(cancellation);
      yield* _updates.stream;
    } on CanceledException catch (_) {
      // Expected when the screen is disposed or a new request supersedes.
    }
  }

  @override
  Future<void> setSelected({
    required int id,
    required bool selected,
    Stream<dynamic>? cancellation,
  }) async {
    try {
      final response = await _api.patch<AllergensListDto>(
        pathUserAllergens,
        body: PatchAllergenRequestDto(id: id, selected: selected),
        cancelable: _cancelable,
        cancellationStream: cancellation,
        deserializer: AllergensListDto.fromJson,
      );
      _updates.add(response.toDomain());
    } on CanceledException catch (_) {
      // Expected when the screen is disposed.
    }
  }

  Future<List<Allergen>> _fetch([Stream<dynamic>? cancellation]) async {
    final response = await _api.get<AllergensListDto>(
      pathUserAllergens,
      cancelable: _cancelable,
      cancellationStream: cancellation,
      deserializer: AllergensListDto.fromJson,
    );
    return response.toDomain();
  }

  void dispose() => _updates.close();
}
