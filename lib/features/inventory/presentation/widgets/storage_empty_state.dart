import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../generated/locale_keys.g.dart';

/// Material-style empty pantry with staggered entrance + floating hero.
class StorageEmptyState extends StatefulWidget {
  const StorageEmptyState({required this.onAdd, super.key});

  final VoidCallback onAdd;

  @override
  State<StorageEmptyState> createState() => _StorageEmptyStateState();
}

class _StorageEmptyStateState extends State<StorageEmptyState>
    with TickerProviderStateMixin {
  late final AnimationController _enter;
  late final AnimationController _float;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
    _float = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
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
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: middleIndent),
        child: Column(
          children: [
            const Spacer(flex: 2),
            FadeTransition(
              opacity: _fade(0, 0.55),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.08),
                  end: Offset.zero,
                ).animate(_fade(0, 0.55)),
                child: AnimatedBuilder(
                  animation: _float,
                  builder: (context, child) {
                    final dy = math.sin(_float.value * math.pi) * 6;
                    return Transform.translate(offset: Offset(0, dy), child: child);
                  },
                  child: _HeroIllustration(isDark: isDark),
                ),
              ),
            ),
            const SizedBox(height: belowHighIndent),
            FadeTransition(
              opacity: _fade(0.35, 0.75),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(_fade(0.35, 0.75)),
                child: Text(
                  LocaleKeys.storage_emptyTitle.tr(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
            const SizedBox(height: belowLowIndent),
            FadeTransition(
              opacity: _fade(0.5, 0.9),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.05),
                  end: Offset.zero,
                ).animate(_fade(0.5, 0.9)),
                child: Text(
                  LocaleKeys.storage_emptyDesc.tr(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ),
            ),
            const Spacer(flex: 3),
            FadeTransition(
              opacity: _fade(0.65, 1),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.12),
                  end: Offset.zero,
                ).animate(_fade(0.65, 1)),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: widget.onAdd,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(LocaleKeys.storage_addProduct.tr()),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      textStyle: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: middleIndent),
          ],
        ),
      ),
    );
  }
}

class _HeroIllustration extends StatelessWidget {
  const _HeroIllustration({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  primary.withValues(alpha: isDark ? 0.28 : 0.18),
                  primary.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          Container(
            width: 148,
            height: 148,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: isDark ? 0.85 : 1,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: primary.withValues(alpha: 0.12),
              ),
              boxShadow: [
                BoxShadow(
                  color: primary.withValues(alpha: isDark ? 0.15 : 0.12),
                  blurRadius: 40,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Icon(
              Icons.kitchen_rounded,
              size: 72,
              color: isDark ? AppColors.success : AppColors.primaryDark,
            ),
          ),
          Positioned(
            right: 28,
            top: 36,
            child: _Orb(
              size: 36,
              color: theme.colorScheme.tertiaryContainer.withValues(
                alpha: isDark ? 0.9 : 1,
              ),
              icon: Icons.eco_rounded,
              iconColor: theme.colorScheme.onTertiaryContainer,
            ),
          ),
          Positioned(
            left: 24,
            bottom: 40,
            child: _Orb(
              size: 32,
              color: theme.colorScheme.secondaryContainer.withValues(
                alpha: isDark ? 0.9 : 1,
              ),
              icon: Icons.calendar_today_rounded,
              iconColor: theme.colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({
    required this.size,
    required this.color,
    required this.icon,
    required this.iconColor,
  });

  final double size;
  final Color color;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: size * 0.48, color: iconColor),
    );
  }
}
