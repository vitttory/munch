import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../generated/locale_keys.g.dart';

/// Animated empty collection for saved recipes.
class SavedRecipesEmptyState extends StatefulWidget {
  const SavedRecipesEmptyState({
    required this.onGenerate,
    super.key,
  });

  final VoidCallback onGenerate;

  @override
  State<SavedRecipesEmptyState> createState() => _SavedRecipesEmptyStateState();
}

class _SavedRecipesEmptyStateState extends State<SavedRecipesEmptyState>
    with TickerProviderStateMixin {
  late final AnimationController _enter;
  late final AnimationController _float;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _enter.dispose();
    _float.dispose();
    super.dispose();
  }

  Animation<double> _fade(double begin, double end) {
    return CurvedAnimation(
      parent: _enter,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: middleIndent),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FadeTransition(
            opacity: _fade(0, 0.6),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.08),
                end: Offset.zero,
              ).animate(_fade(0, 0.6)),
              child: AnimatedBuilder(
                animation: _float,
                builder: (context, child) {
                  final dy = math.sin(_float.value * math.pi) * 5;
                  return Transform.translate(offset: Offset(0, dy), child: child);
                },
                child: _BookmarkHero(theme: theme),
              ),
            ),
          ),
          const SizedBox(height: belowHighIndent),
          FadeTransition(
            opacity: _fade(0.35, 0.8),
            child: Text(
              LocaleKeys.recipes_savedEmptyTitle.tr(),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
              ),
            ),
          ),
          const SizedBox(height: belowLowIndent),
          FadeTransition(
            opacity: _fade(0.5, 0.95),
            child: Text(
              LocaleKeys.recipes_savedEmptyDesc.tr(),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: belowHighIndent),
          FadeTransition(
            opacity: _fade(0.65, 1),
            child: FilledButton.icon(
              onPressed: widget.onGenerate,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(LocaleKeys.recipes_generateFromPantry.tr()),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: middleIndent,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookmarkHero extends StatelessWidget {
  const _BookmarkHero({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final primary = theme.colorScheme.primary;

    return SizedBox(
      width: 180,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  primary.withValues(alpha: 0.2),
                  primary.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          Container(
            width: 132,
            height: 132,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              Icons.menu_book_rounded,
              size: 64,
              color: AppColors.primaryDark,
            ),
          ),
          Positioned(
            right: 24,
            top: 28,
            child: _MiniBadge(
              color: theme.colorScheme.tertiaryContainer,
              icon: Icons.auto_awesome_rounded,
              iconColor: theme.colorScheme.onTertiaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({
    required this.color,
    required this.icon,
    required this.iconColor,
  });

  final Color color;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, size: 18, color: iconColor),
    );
  }
}
