import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/splash_constants.dart';
import 'core/logger/app_logger.dart';
import 'core/router/router_provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/auth/data/auth_session_providers.dart';
import 'firebase_options.dart';
import 'shared/money/exchange_rate_provider.dart';
import 'shared/notifications/app_notification_host.dart';

void main() => runZonedGuarded(
  () async {
    final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await EasyLocalization.ensureInitialized();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
      appLogger.e(
        'FlutterError',
        error: details.exception,
        stackTrace: details.stack,
      );
    };

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      appLogger.e('PlatformDispatcher error', error: error, stackTrace: stack);
      return true;
    };

    runApp(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('uk')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        useOnlyLangCode: true,
        useFallbackTranslations: true,
        child: const ProviderScope(child: MunchApp()),
      ),
    );
  },
  (Object error, StackTrace stackTrace) {
    appLogger.e('Uncaught error', error: error, stackTrace: stackTrace);
  },
);

class MunchApp extends ConsumerStatefulWidget {
  const MunchApp({super.key});

  @override
  ConsumerState<MunchApp> createState() => _MunchAppState();
}

class _MunchAppState extends ConsumerState<MunchApp> {
  final _splashStartedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(usdUahRateProvider);
      await ref.read(authSessionServiceProvider).restoreProfile();
      if (!mounted) return;
      await _removeSplash();
    });
  }

  Future<void> _removeSplash() async {
    final elapsed = DateTime.now().difference(_splashStartedAt);
    final remaining = kMinSplashDuration - elapsed;
    if (remaining > Duration.zero) {
      await Future.delayed(remaining);
    }

    FlutterNativeSplash.remove();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(appThemeModeProvider);
    final materialThemeMode = themeModeFromApp(themeMode);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Munch',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: materialThemeMode,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      builder: (context, child) =>
          AppNotificationHost(child: child ?? const SizedBox.shrink()),
      routerConfig: router.config(),
    );
  }
}
