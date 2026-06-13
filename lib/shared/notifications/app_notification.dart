enum AppNotificationType { success, error, info }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.message,
    required this.type,
    this.duration = const Duration(seconds: 3),
  });

  final int id;
  final String message;
  final AppNotificationType type;
  final Duration duration;
}
