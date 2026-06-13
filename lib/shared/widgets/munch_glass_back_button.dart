import 'dart:ui';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

/// iOS-style frosted back control for hero/image app bars.
class MunchGlassBackButton extends StatelessWidget {
  const MunchGlassBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Center(
        child: MunchGlassIconButton(
          icon: Icons.arrow_back_ios_new_rounded,
          onPressed: onPressed ?? () => context.router.maybePop(),
        ),
      ),
    );
  }
}

class MunchGlassIconButton extends StatelessWidget {
  const MunchGlassIconButton({
    required this.icon,
    required this.onPressed,
    super.key,
    this.size = 40,
    this.iconSize = 18,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Material(
          color: Colors.black.withValues(alpha: 0.38),
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(
                icon,
                size: iconSize,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
