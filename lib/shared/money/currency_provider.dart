import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/auth_session_providers.dart';
import '../../features/auth/domain/auth_user.dart';
import '../../features/auth/domain/auth_session.dart';
import '../../features/profile/data/providers.dart';
import 'app_currency.dart';

const _prefKey = 'app_currency';

final appCurrencyProvider =
    NotifierProvider<AppCurrencyNotifier, AppCurrency>(AppCurrencyNotifier.new);

class AppCurrencyNotifier extends Notifier<AppCurrency> {
  SharedPreferences? _prefs;
  var _hydrated = false;

  @override
  AppCurrency build() {
    ref.listen<AsyncValue<AuthSession?>>(
      authSessionProvider,
      (_, next) {
        final session = next.valueOrNull;
        if (session != null) {
          _applyCurrency(AppCurrency.fromCode(session.user.currency));
        }
      },
    );

    Future.microtask(_hydrate);
    return AppCurrency.usd;
  }

  Future<void> _hydrate() async {
    if (_hydrated) return;
    _hydrated = true;

    _prefs = await SharedPreferences.getInstance();
    final cached = _prefs!.getString(_prefKey);
    if (cached != null) {
      _applyCurrency(AppCurrency.fromCode(cached));
    }

    final session = ref.read(authSessionProvider).valueOrNull;
    if (session == null) return;

    try {
      final user = await ref.read(userRepositoryProvider).fetchUser();
      _applyCurrency(AppCurrency.fromCode(user.currency));
      await _persist(user.currency);
      _updateSessionUser(user);
    } catch (_) {
      _applyCurrency(AppCurrency.fromCode(session.user.currency));
    }
  }

  Future<void> setCurrency(AppCurrency currency) async {
    final previous = state;
    _applyCurrency(currency);

    try {
      final user =
          await ref.read(userRepositoryProvider).updateCurrency(currency.code);
      await _persist(user.currency);
      _updateSessionUser(user);
    } catch (e) {
      _applyCurrency(previous);
      rethrow;
    }
  }

  void _applyCurrency(AppCurrency currency) {
    if (state == currency) return;
    state = currency;
  }

  Future<void> _persist(String code) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    _prefs = prefs;
    await prefs.setString(_prefKey, code);
  }

  void _updateSessionUser(AuthUser user) {
    final bus = ref.read(authProfileBusProvider);
    final session = bus.valueOrNull;
    if (session == null) return;
    bus.add(session.copyWith(user: user));
  }
}
