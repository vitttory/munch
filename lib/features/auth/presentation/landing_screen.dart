import 'dart:ui';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../generated/locale_keys.g.dart';
import '../../../shared/notifications/app_notification_controller.dart';
import '../../../shared/widgets/local_image.dart';
import '../../../shared/widgets/munch_loader.dart';
import 'providers.dart';

const _buttonRadius = BorderRadius.all(Radius.circular(aboveLowIndent));

@RoutePage()
class LandingScreen extends ConsumerStatefulWidget {
  const LandingScreen({super.key});

  @override
  ConsumerState<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends ConsumerState<LandingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance;
  late final Animation<double> _fade;
  late final Animation<Offset> _heroSlide;
  late final Animation<Offset> _panelSlide;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 880),
    );
    final curve = CurvedAnimation(
      parent: _entrance,
      curve: Curves.easeOutCubic,
    );
    _fade = Tween<double>(begin: 0, end: 1).animate(curve);
    _heroSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(curve);
    _panelSlide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _entrance,
            curve: const Interval(0.15, 1, curve: Curves.easeOutCubic),
          ),
        );
    _entrance.forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final landing = ref.watch(landingControllerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          _LandingBackdrop(isDark: isDark),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: middleIndent),
              child: Column(
                children: [
                  const SizedBox(height: belowLowIndent),
                  Expanded(
                    child: FadeTransition(
                      opacity: _fade,
                      child: SlideTransition(
                        position: _heroSlide,
                        child: const Center(child: _HeroSection()),
                      ),
                    ),
                  ),
                  FadeTransition(
                    opacity: _fade,
                    child: SlideTransition(
                      position: _panelSlide,
                      child: _LoginSection(
                        isLoading: landing.isLoading,
                        error: landing.error,
                        onGoogleLogin: () => ref
                            .read(landingControllerProvider.notifier)
                            .signInWithGoogle(),
                        onAppleLogin: () {
                          ref.notify.info(
                            LocaleKeys.landing_appleComingSoon.tr(),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: belowMediumIndent),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LandingBackdrop extends StatelessWidget {
  const _LandingBackdrop({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final base = isDark ? AppColors.background : AppColors.lightBackground;
    final mid = isDark ? const Color(0xFF121A22) : const Color(0xFFEEF4F1);
    final accent = isDark ? const Color(0xFF0D1F18) : const Color(0xFFE8F7F1);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base, mid, accent],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: _GlowOrb(
              size: 280,
              color: AppColors.primary.withValues(alpha: isDark ? 0.22 : 0.18),
            ),
          ),
          Positioned(
            bottom: 120,
            left: -100,
            child: _GlowOrb(
              size: 240,
              color: AppColors.success.withValues(alpha: isDark ? 0.12 : 0.14),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = theme.colorScheme.onSurfaceVariant;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _BrandMark(),
        const SizedBox(height: belowHighIndent),
        const _BrandTitle(),
        const SizedBox(height: belowLowIndent + halfOfLowestIndent),
        Text(
          LocaleKeys.landing_tagline.tr(),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: muted,
            height: 1.55,
            fontSize: lowIndent,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: belowHighIndent),
        Row(
          children: [
            Expanded(
              child: _FeatureChip(
                icon: Icons.barcode_reader,
                label: LocaleKeys.landing_featureScan.tr(),
                isDark: isDark,
              ),
            ),
            const SizedBox(width: lowestIndent),
            Expanded(
              child: _FeatureChip(
                icon: Icons.calendar_today_rounded,
                label: LocaleKeys.landing_featureTrack.tr(),
                isDark: isDark,
              ),
            ),
            const SizedBox(width: lowestIndent),
            Expanded(
              child: _FeatureChip(
                icon: Icons.eco_rounded,
                label: LocaleKeys.landing_featureSave.tr(),
                isDark: isDark,
              ),
            ),
            const SizedBox(width: lowestIndent),
            Expanded(
              child: _FeatureChip(
                icon: Icons.restaurant_menu_rounded,
                label: LocaleKeys.landing_featureCook.tr(),
                isDark: isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  static const _iconScreenFraction = 0.48;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final iconSize = screen.shortestSide * _iconScreenFraction;

    return LocalImage(
      assetPath: 'assets/branding/app_icon.png',
      width: iconSize,
      height: iconSize,
    );
  }
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  static const _titleSize = 42.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const gradient = LinearGradient(
      colors: [AppColors.primary, AppColors.success],
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
    );
    final titleStyle = theme.textTheme.displayMedium?.copyWith(
      fontSize: _titleSize,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.2,
      height: 1,
      color: Colors.white,
    );
    final aiStyle = titleStyle?.copyWith(
      letterSpacing: -0.8,
      color: AppColors.success,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => gradient.createShader(bounds),
          child: Text(LocaleKeys.landing_appName.tr(), style: titleStyle),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                left: halfOfLowestIndent + tinyIndent,
              ),
              child: Text(LocaleKeys.landing_appNameAi.tr(), style: aiStyle),
            ),
            Positioned(
              top: -halfOfLowestIndent - tinyIndent,
              right: -belowLowIndent,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.warning.withValues(alpha: 0.5),
                      blurRadius: aboveLowestIndent,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: aboveLowIndent,
                  color: AppColors.warning,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TermsFootnote extends StatelessWidget {
  const _TermsFootnote();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
      height: 1.45,
      fontSize: 11.5,
    );
    final link = base?.copyWith(
      color: AppColors.primary,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationColor: AppColors.primary.withValues(alpha: 0.55),
    );

    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: LocaleKeys.landing_termsLead.tr()),
          TextSpan(text: LocaleKeys.landing_terms.tr(), style: link),
          TextSpan(text: LocaleKeys.landing_termsJoin.tr()),
          TextSpan(text: LocaleKeys.landing_privacy.tr(), style: link),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.icon,
    required this.label,
    required this.isDark,
  });

  final IconData icon;
  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final fill = isDark
        ? AppColors.cardElevated.withValues(alpha: 0.85)
        : Colors.white.withValues(alpha: 0.9);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : AppColors.lightBorder.withValues(alpha: 0.9);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: halfOfLowestIndent + tinyIndent,
        vertical: aboveLowestIndent,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(lowIndent),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: lowIndent,
            offset: Offset(0, halfOfLowestIndent + tinyIndent),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: belowMediumIndent, color: AppColors.primary),
          const SizedBox(height: halfOfLowestIndent + tinyIndent),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginSection extends StatelessWidget {
  const _LoginSection({
    required this.isLoading,
    required this.error,
    required this.onGoogleLogin,
    required this.onAppleLogin,
  });

  final bool isLoading;
  final String? error;
  final VoidCallback onGoogleLogin;
  final VoidCallback onAppleLogin;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (error != null) ...[
          _ErrorBanner(message: error!),
          const SizedBox(height: belowLowIndent + halfOfLowestIndent),
        ],
        _SocialButton(
          leading: const _GoogleLogo(),
          label: LocaleKeys.landing_continueWithGoogle.tr(),
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1F2937),
          onPressed: isLoading ? null : onGoogleLogin,
          showProgress: isLoading,
          elevated: true,
        ),
        const SizedBox(height: belowLowIndent),
        _SocialButton(
          leading: const Icon(
            Icons.apple_rounded,
            color: Colors.white,
            size: belowHighIndent - tinyIndent,
          ),
          label: LocaleKeys.landing_continueWithApple.tr(),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2D2D2D), Color(0xFF0A0A0A)],
          ),
          foregroundColor: Colors.white,
          onPressed: isLoading ? null : onAppleLogin,
        ),
        const SizedBox(height: aboveLowIndent),
        const _TermsFootnote(),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: belowLowIndent + halfOfLowestIndent,
        vertical: aboveLowestIndent,
      ),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(
          belowLowIndent + halfOfLowestIndent,
        ),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.danger,
            size: belowMediumIndent,
          ),
          const SizedBox(width: aboveLowestIndent),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.danger,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleLogo extends StatelessWidget {
  const _GoogleLogo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: middleIndent - tinyIndent,
      height: middleIndent - tinyIndent,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 1;
    const stroke = 3.2;

    void arc(Color color, double start, double sweep) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        paint,
      );
    }

    arc(const Color(0xFFEA4335), -0.45, 1.35);
    arc(const Color(0xFFFBBC05), 0.9, 1.1);
    arc(const Color(0xFF34A853), 2.0, 1.15);
    arc(const Color(0xFF4285F4), 3.15, 1.25);

    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.48,
        size.height * 0.42,
        size.width * 0.5,
        stroke,
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.leading,
    required this.label,
    this.backgroundColor,
    this.foregroundColor = Colors.white,
    this.gradient,
    this.onPressed,
    this.showProgress = false,
    this.elevated = false,
  });

  final Widget leading;
  final String label;
  final Color? backgroundColor;
  final Color foregroundColor;
  final LinearGradient? gradient;
  final VoidCallback? onPressed;
  final bool showProgress;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final bg = gradient != null
        ? null
        : (backgroundColor ?? Colors.white).withValues(
            alpha: enabled ? 1 : 0.55,
          );

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: _buttonRadius,
          gradient: enabled ? gradient : null,
          color: enabled ? bg : bg,
          boxShadow: elevated && enabled
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: lowIndent,
                    offset: Offset(0, halfOfLowestIndent + tinyIndent),
                  ),
                ]
              : null,
          border: gradient == null
              ? Border.all(
                  color: Theme.of(
                    context,
                  ).colorScheme.outlineVariant.withValues(alpha: 0.45),
                )
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: _buttonRadius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: belowMediumIndent),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (showProgress)
                    MunchLoader(
                      size: middleIndent - tinyIndent,
                      strokeWidth: 2.2,
                      color: foregroundColor,
                    )
                  else ...[
                    leading,
                    const SizedBox(width: belowLowIndent),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: foregroundColor,
                        fontWeight: FontWeight.w600,
                        fontSize: lowIndent,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
