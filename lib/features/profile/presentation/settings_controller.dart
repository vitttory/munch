import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../auth/domain/auth_session_service.dart';
import '../../../shared/network/app_exception.dart';
import 'settings_state.dart';

class SettingsController extends StateNotifier<SettingsState> {
  SettingsController(this._auth, this._router) : super(const SettingsState());

  final AuthSessionService _auth;
  final StackRouter _router;

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _auth.signOut();
      state = const SettingsState();
      _goToLanding();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _message(e));
    }
  }

  Future<void> deleteAccount() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _auth.deleteAccount();
      state = const SettingsState();
      _goToLanding();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _message(e));
    }
  }

  void _goToLanding() {
    _router.popUntilRoot();
    _router.replaceAll([const LandingRoute()]);
  }

  String _message(Object e) =>
      e is AppException ? e.message : AppException.from(e).message;
}
