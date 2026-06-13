import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/providers/public_api_provider.dart';
import 'data/exchange_rate_repository.dart';

const _prefRateKey = 'usd_uah_rate';
const _prefUpdatedKey = 'usd_uah_rate_updated';
const _cacheTtl = Duration(hours: 6);

/// Last-resort fallback when API and cache are unavailable.
const exchangeRateFallback = 41.0;

final exchangeRateRepositoryProvider = Provider<ExchangeRateRepository>((ref) {
  return ExchangeRateRepository(ref.watch(publicApiProvider));
});

final usdUahRateProvider =
    AsyncNotifierProvider<UsdUahRateNotifier, double>(UsdUahRateNotifier.new);

class UsdUahRateNotifier extends AsyncNotifier<double> {
  @override
  Future<double> build() => _load();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetchRemote());
  }

  Future<double> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getDouble(_prefRateKey);
    final updatedMs = prefs.getInt(_prefUpdatedKey);

    if (cached != null && cached > 0 && updatedMs != null) {
      final age = DateTime.now().difference(
        DateTime.fromMillisecondsSinceEpoch(updatedMs),
      );
      if (age < _cacheTtl) return cached;
    }

    try {
      return await _fetchRemote();
    } catch (_) {
      if (cached != null && cached > 0) return cached;
      return exchangeRateFallback;
    }
  }

  Future<double> _fetchRemote() async {
    final dto = await ref.read(exchangeRateRepositoryProvider).fetchUsdUah();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_prefRateKey, dto.rate);
    await prefs.setInt(_prefUpdatedKey, DateTime.now().millisecondsSinceEpoch);
    return dto.rate;
  }
}

/// Current USD→UAH rate for formatting (uses cache/fallback while loading).
double readUsdUahRate(WidgetRef ref) {
  return ref.watch(usdUahRateProvider).valueOrNull ?? exchangeRateFallback;
}
