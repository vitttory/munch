import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/router_provider.dart';
import '../data/auth_session_providers.dart';
import 'landing/landing_controller.dart';
import 'landing/landing_state.dart';

final landingControllerProvider =
    StateNotifierProvider.autoDispose<LandingController, LandingState>(
      (ref) => LandingController(
        ref.watch(authSessionServiceProvider),
        ref.watch(routerProvider),
      ),
    );
