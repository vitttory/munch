import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Strips global outline/fill from [TextField].
ThemeData borderlessTextFieldTheme(ThemeData theme) {
  return theme.copyWith(
    inputDecorationTheme: const InputDecorationTheme(
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      contentPadding: EdgeInsets.zero,
      isDense: true,
      isCollapsed: true,
    ),
  );
}

InputDecoration _underlineDecoration(ThemeData theme, bool focused) {
  return InputDecoration(
    border: InputBorder.none,
    enabledBorder: UnderlineInputBorder(
      borderSide: BorderSide(
        color: theme.colorScheme.outlineVariant.withValues(
          alpha: focused ? 0 : 0.45,
        ),
      ),
    ),
    focusedBorder: const UnderlineInputBorder(
      borderSide: BorderSide(color: AppColors.primary, width: 2),
    ),
    contentPadding: const EdgeInsets.only(bottom: 2),
    isDense: true,
    isCollapsed: true,
    filled: false,
  );
}

Widget buildEditableUnderlineRow({
  required BuildContext context,
  required TextEditingController controller,
  required FocusNode focus,
  required bool focused,
  required TextStyle style,
  required VoidCallback onCommit,
}) {
  final theme = Theme.of(context);
  final editColor = focused
      ? AppColors.primary
      : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.75);

  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(
        child: Theme(
          data: borderlessTextFieldTheme(theme),
          child: TextField(
            controller: controller,
            focusNode: focus,
            style: style,
            cursorColor: AppColors.primary,
            cursorWidth: 2.5,
            decoration: _underlineDecoration(theme, focused),
            textInputAction: TextInputAction.done,
            maxLines: 1,
            onSubmitted: (_) {
              onCommit();
              focus.unfocus();
            },
          ),
        ),
      ),
      const SizedBox(width: 6),
      GestureDetector(
        onTap: () {
          if (!focus.hasFocus) focus.requestFocus();
        },
        child: Icon(
          Icons.drive_file_rename_outline_rounded,
          size: 20,
          color: editColor,
        ),
      ),
    ],
  );
}

/// Title field for [AppBar.title] — always editable.
class MunchTitleField extends StatefulWidget {
  const MunchTitleField({
    required this.value,
    required this.onCommit,
    this.style,
    this.forAppBar = false,
    super.key,
  });

  final String value;
  final ValueChanged<String> onCommit;
  final TextStyle? style;
  final bool forAppBar;

  @override
  State<MunchTitleField> createState() => _MunchTitleFieldState();
}

class _MunchTitleFieldState extends State<MunchTitleField> {
  late final TextEditingController _controller;
  late final FocusNode _focus;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    _focus = FocusNode()..addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant MunchTitleField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_focus.hasFocus) {
      _controller.text = widget.value;
    }
  }

  void _onFocusChange() {
    setState(() => _focused = _focus.hasFocus);
    if (!_focus.hasFocus) _commit();
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _commit() => widget.onCommit(_controller.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = widget.style ??
        (widget.forAppBar
            ? theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              )
            : theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                height: 1.15,
                color: theme.colorScheme.onSurface,
              )) ??
        const TextStyle(fontSize: 20, fontWeight: FontWeight.w700);

    return buildEditableUnderlineRow(
      context: context,
      controller: _controller,
      focus: _focus,
      focused: _focused,
      style: style,
      onCommit: _commit,
    );
  }
}

/// List row field — underline + edit icon, same as [MunchTitleField].
class MunchBorderlessField extends StatefulWidget {
  const MunchBorderlessField({
    required this.value,
    required this.onCommit,
    this.style,
    super.key,
  });

  final String value;
  final ValueChanged<String> onCommit;
  final TextStyle? style;

  @override
  State<MunchBorderlessField> createState() => _MunchBorderlessFieldState();
}

class _MunchBorderlessFieldState extends State<MunchBorderlessField> {
  late final TextEditingController _controller;
  late final FocusNode _focus;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
    _focus = FocusNode()..addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant MunchBorderlessField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_focus.hasFocus) {
      _controller.text = widget.value;
    }
  }

  void _onFocusChange() {
    setState(() => _focused = _focus.hasFocus);
    if (!_focus.hasFocus) _commit();
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _commit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      _controller.text = widget.value;
      return;
    }
    widget.onCommit(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = (widget.style ??
            theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            )) ??
        const TextStyle(fontSize: 16, fontWeight: FontWeight.w600);

    return buildEditableUnderlineRow(
      context: context,
      controller: _controller,
      focus: _focus,
      focused: _focused,
      style: style,
      onCommit: _commit,
    );
  }
}
