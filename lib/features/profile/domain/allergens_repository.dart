import 'allergen.dart';

abstract class AllergensRepository {
  Stream<List<Allergen>> watchAllergens([Stream<dynamic>? cancellation]);

  Future<void> setSelected({
    required int id,
    required bool selected,
    Stream<dynamic>? cancellation,
  });
}
