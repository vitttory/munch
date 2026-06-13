import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/space.dart';
import '../domain/storage.dart';
import '../domain/inventory_defaults.dart';

/// Local-only spaces/storages until location API exists (legacy drill-down screens).
class InventoryLocalState {
  const InventoryLocalState({
    required this.spaces,
    required this.storages,
  });

  final List<Space> spaces;
  final List<Storage> storages;

  String get primaryStorageId =>
      storages.isNotEmpty ? storages.first.id : kDefaultStorageId;

  List<Storage> storagesInSpace(String spaceId) =>
      storages.where((s) => s.spaceId == spaceId).toList();

  Space? space(String id) {
    try {
      return spaces.firstWhere((s) => s.id == id);
    } on StateError {
      return null;
    }
  }

  Storage? storage(String id) {
    try {
      return storages.firstWhere((s) => s.id == id);
    } on StateError {
      return null;
    }
  }
}

InventoryLocalState _initialInventoryLocal() => InventoryLocalState(
      spaces: const [
        Space(id: 'space-1', name: 'Kitchen', icon: 'kitchen'),
      ],
      storages: const [
        Storage(
          id: kDefaultStorageId,
          spaceId: 'space-1',
          name: 'Fridge',
          type: StorageType.fridge,
        ),
      ],
    );

class InventoryLocalController extends StateNotifier<InventoryLocalState> {
  InventoryLocalController() : super(_initialInventoryLocal());

  void addStorage(Storage storage) {
    state = InventoryLocalState(
      spaces: state.spaces,
      storages: [...state.storages, storage],
    );
  }
}

final inventoryLocalControllerProvider =
    StateNotifierProvider<InventoryLocalController, InventoryLocalState>(
  (ref) => InventoryLocalController(),
);

final inventoryLocalProvider = Provider<InventoryLocalState>(
  (ref) => ref.watch(inventoryLocalControllerProvider),
);
