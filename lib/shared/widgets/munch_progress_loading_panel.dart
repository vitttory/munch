import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';

/// Progress bar with percentage for long-running AI tasks.
class MunchProgressLoadingPanel extends StatelessWidget {
  const MunchProgressLoadingPanel({
    required this.progress,
    required this.title,
    super.key,
    this.subtitle,
    this.icon = Icons.auto_awesome_rounded,
    this.lightStyle = false,
  });

  final double progress;
  final String title;
  final String? subtitle;
  final IconData icon;
  final bool lightStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clamped = progress.clamp(0.0, 1.0);
    final percent = (clamped * 100).round();
    final titleColor = lightStyle ? Colors.white : theme.colorScheme.onSurface;
    final subtitleColor = lightStyle
        ? Colors.white.withValues(alpha: 0.82)
        : theme.colorScheme.onSurfaceVariant;
    final trackColor = lightStyle
        ? Colors.white.withValues(alpha: 0.22)
        : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.85);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: lightStyle
                  ? Colors.white.withValues(alpha: 0.14)
                  : AppColors.primary.withValues(alpha: 0.12),
              boxShadow: lightStyle
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              icon,
              size: 34,
              color: lightStyle ? Colors.white : AppColors.primary,
            ),
          ),
          const SizedBox(height: belowMediumIndent),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: titleColor,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: belowLowIndent),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: subtitleColor,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: belowHighIndent),
          Text(
            '$percent%',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: lightStyle ? Colors.white : AppColors.primary,
            ),
          ),
          const SizedBox(height: belowLowIndent),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: trackColor),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: clamped,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: lightStyle
                              ? [
                                  Colors.white.withValues(alpha: 0.85),
                                  Colors.white,
                                ]
                              : [
                                  AppColors.primary,
                                  AppColors.success,
                                ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: (lightStyle ? Colors.white : AppColors.primary)
                                .withValues(alpha: 0.35),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
