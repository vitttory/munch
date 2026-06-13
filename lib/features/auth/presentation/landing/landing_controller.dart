import 'package:auto_route/auto_route.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../core/router/app_router.dart';
import '../../../../shared/network/app_exception.dart';
import '../../../../shared/utils/utils.dart';
import '../../domain/auth_canceled_exception.dart';
import '../../domain/auth_session_service.dart';
import 'landing_state.dart';

class LandingController extends StateNotifier<LandingState>
    with SubscriptionManager {
  LandingController(this._auth, this._router) : super(const LandingState()) {
    _auth
        .observeProfile()
        .whereNotNull()
        .listen((_) => _goToApp())
        .addToList(this);
  }

  final AuthSessionService _auth;
  final StackRouter _router;

  Future<void> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _auth.signInWithGoogle();
      state = state.copyWith(isLoading: false);
    } on AuthCanceledException {
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: _message(e));
    }
  }

  void _goToApp() => _router.replaceAll([const RootRoute()]);

  String _message(Object e) =>
      e is AppException ? e.message : AppException.from(e).message;

  @override
  void dispose() {
    cancelSubscriptions();
    super.dispose();
  }
}
