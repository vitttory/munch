import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/utils/utils.dart';
import '../../domain/allergens_repository.dart';
import 'allergens_state.dart';

class AllergensController extends StateNotifier<AllergensState>
    with SubscriptionManager {
  AllergensController(this._repository) : super(const AllergensState()) {
    _repository
        .watchAllergens(cancellation)
        .listen(
          (items) => state = AllergensState(items: items),
          onError: (_) => state = const AllergensState(items: []),
        )
        .addToList(this);
  }

  final AllergensRepository _repository;

  Future<void> toggle(int id) async {
    final items = state.items;
    if (items == null) return;

    final allergen = items.firstWhereOrNull((item) => item.id == id);
    if (allergen == null) return;

    await _repository.setSelected(
      id: allergen.id,
      selected: !allergen.selected,
      cancellation: cancellation,
    );
  }

  @override
  void dispose() {
    cancelSubscriptions();
    super.dispose();
  }
}
