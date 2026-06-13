import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';

/// Form bottom sheet that shifts above the keyboard.
Future<T?> showMunchFormBottomSheet<T>({
  required BuildContext context,
  required Widget Function(BuildContext sheetContext) builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: builder(sheetContext),
    ),
  );
}

/// Rounded top surface for [showMunchFormBottomSheet].
class MunchBottomSheetSurface extends StatelessWidget {
  const MunchBottomSheetSurface({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(belowHighIndent),
        ),
      ),
      child: child,
    );
  }
}
