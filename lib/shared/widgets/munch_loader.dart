import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';

/// Platform-adaptive loading indicator for Munch.
class MunchLoader extends StatelessWidget {
  const MunchLoader({
    super.key,
    this.size,
    this.strokeWidth,
    this.color,
  });

  final double? size;
  final double? strokeWidth;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final dimension = size ?? middleIndent;
    final resolvedColor = color ?? Theme.of(context).colorScheme.primary;

    return SizedBox(
      width: dimension,
      height: dimension,
      child: CircularProgressIndicator.adaptive(
        strokeWidth: strokeWidth ?? 2,
        valueColor: AlwaysStoppedAnimation<Color>(resolvedColor),
      ),
    );
  }
}
