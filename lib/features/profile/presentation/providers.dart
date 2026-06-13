import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/router_provider.dart';
import '../../auth/data/auth_session_providers.dart';
import '../data/providers.dart';
import 'allergens/allergens_controller.dart';
import 'allergens/allergens_state.dart';
import 'settings_controller.dart';
import 'settings_state.dart';

final allergensControllerProvider =
    StateNotifierProvider.autoDispose<AllergensController, AllergensState>(
      (ref) => AllergensController(ref.watch(allergensRepositoryProvider)),
    );

/// Selected allergen labels (normalized) for barcode highlighting.
final userAllergenLabelsProvider = Provider.autoDispose<Set<String>>((ref) {
  final items = ref.watch(allergensControllerProvider).items;
  if (items == null) return {};
  return {
    for (final allergen in items)
      if (allergen.selected) ...allergen.allMatchTokens,
  };
});

final settingsControllerProvider =
    StateNotifierProvider.autoDispose<SettingsController, SettingsState>(
      (ref) => SettingsController(
        ref.watch(authSessionServiceProvider),
        ref.watch(routerProvider),
      ),
    );
