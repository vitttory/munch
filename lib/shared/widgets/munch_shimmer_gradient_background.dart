import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Animated emerald/teal gradient backdrop for AI loading states.
class MunchShimmerGradientBackground extends StatefulWidget {
  const MunchShimmerGradientBackground({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  State<MunchShimmerGradientBackground> createState() =>
      _MunchShimmerGradientBackgroundState();
}

class _MunchShimmerGradientBackgroundState
    extends State<MunchShimmerGradientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = isDark ? AppColors.background : AppColors.lightBackground;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final angle = t * math.pi * 2;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: base,
            gradient: LinearGradient(
              begin: Alignment(math.cos(angle), -1),
              end: Alignment(-math.cos(angle), 1),
              colors: [
                Color.lerp(
                  base,
                  AppColors.primary.withValues(alpha: isDark ? 0.28 : 0.16),
                  0.45 + 0.35 * math.sin(angle),
                )!,
                Color.lerp(
                  base,
                  AppColors.success.withValues(alpha: isDark ? 0.22 : 0.12),
                  0.35 + 0.35 * math.cos(angle + 1.2),
                )!,
                Color.lerp(
                  base,
                  AppColors.warning.withValues(alpha: isDark ? 0.14 : 0.08),
                  0.25 + 0.25 * math.sin(angle + 2.4),
                )!,
              ],
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
