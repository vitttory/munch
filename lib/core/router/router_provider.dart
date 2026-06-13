import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_router.dart';

/// Root [AppRouter] for auto_route navigation from controllers/interactors.
final routerProvider = Provider<AppRouter>((ref) => AppRouter());
