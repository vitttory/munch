import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import 'app_notification.dart';
import 'app_notification_controller.dart';

/// Wraps the app root and renders styled top toasts from [appNotificationProvider].
class AppNotificationHost extends ConsumerWidget {
  const AppNotificationHost({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notification = ref.watch(appNotificationProvider);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (notification != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _TopNotificationBanner(
              key: ValueKey(notification.id),
              notification: notification,
              onDismiss: () => ref.read(appNotificationProvider.notifier).dismiss(),
            ),
          ),
      ],
    );
  }
}

class _TopNotificationBanner extends StatefulWidget {
  const _TopNotificationBanner({
    required super.key,
    required this.notification,
    required this.onDismiss,
  });

  final AppNotification notification;
  final VoidCallback onDismiss;

  @override
  State<_TopNotificationBanner> createState() => _TopNotificationBannerState();
}

class _TopNotificationBannerState extends State<_TopNotificationBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 220),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _dismissAnimated() async {
    if (!mounted) return;
    await _controller.reverse();
    if (mounted) widget.onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = _accentForType(widget.notification.type);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          middleIndent,
          belowLowIndent,
          middleIndent,
          0,
        ),
        child: SlideTransition(
          position: _slide,
          child: FadeTransition(
            opacity: _fade,
            child: Material(
              color: Colors.transparent,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.cardElevated : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: accent.withValues(alpha: isDark ? 0.35 : 0.22),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: _dismissAnimated,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      belowLowIndent,
                      belowLowIndent,
                      lowIndent,
                      belowLowIndent,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: isDark ? 0.22 : 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _iconForType(widget.notification.type),
                            size: 20,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: belowLowIndent),
                        Expanded(
                          child: Text(
                            widget.notification.message,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: belowLowIndent),
                        SizedBox(
                          width: 32,
                          height: 32,
                          child: IconButton(
                            onPressed: _dismissAnimated,
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _accentForType(AppNotificationType type) {
    return switch (type) {
      AppNotificationType.success => AppColors.success,
      AppNotificationType.error => AppColors.danger,
      AppNotificationType.info => AppColors.primary,
    };
  }

  IconData _iconForType(AppNotificationType type) {
    return switch (type) {
      AppNotificationType.success => Icons.check_rounded,
      AppNotificationType.error => Icons.error_outline_rounded,
      AppNotificationType.info => Icons.info_outline_rounded,
    };
  }
}
