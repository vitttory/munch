import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_notification.dart';

class AppNotificationController extends StateNotifier<AppNotification?> {
  AppNotificationController() : super(null);

  Timer? _dismissTimer;
  int _nextId = 0;

  void show(
    String message, {
    AppNotificationType type = AppNotificationType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    _dismissTimer?.cancel();
    state = AppNotification(
      id: _nextId++,
      message: message,
      type: type,
      duration: duration,
    );
    _dismissTimer = Timer(duration, dismiss);
  }

  void success(String message, {Duration duration = const Duration(seconds: 3)}) {
    show(message, type: AppNotificationType.success, duration: duration);
  }

  void error(String message, {Duration duration = const Duration(seconds: 4)}) {
    show(message, type: AppNotificationType.error, duration: duration);
  }

  void info(String message, {Duration duration = const Duration(seconds: 3)}) {
    show(message, type: AppNotificationType.info, duration: duration);
  }

  void dismiss() {
    _dismissTimer?.cancel();
    state = null;
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    super.dispose();
  }
}

final appNotificationProvider =
    StateNotifierProvider<AppNotificationController, AppNotification?>(
  (ref) => AppNotificationController(),
);

extension AppNotificationRef on WidgetRef {
  AppNotificationController get notify =>
      read(appNotificationProvider.notifier);
}
