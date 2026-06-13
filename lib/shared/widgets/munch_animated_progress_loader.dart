import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import 'munch_progress_loading_panel.dart';
import 'munch_shimmer_gradient_background.dart';
import 'munch_simulated_progress_controller.dart';

/// Full-screen AI loader with animated gradient and simulated progress.
class MunchAnimatedProgressLoader extends StatefulWidget {
  const MunchAnimatedProgressLoader({
    required this.title,
    super.key,
    this.subtitle,
    this.icon = Icons.auto_awesome_rounded,
    this.padding = const EdgeInsets.all(24),
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final EdgeInsets padding;

  @override
  State<MunchAnimatedProgressLoader> createState() =>
      _MunchAnimatedProgressLoaderState();
}

class _MunchAnimatedProgressLoaderState extends State<MunchAnimatedProgressLoader> {
  final _progressController = MunchSimulatedProgressController();
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    _progressController.onChanged = (value) {
      if (mounted) setState(() => _progress = value);
    };
    _progressController.start();
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MunchShimmerGradientBackground(
      child: Center(
        child: Padding(
          padding: widget.padding,
          child: MunchProgressLoadingPanel(
            progress: _progress,
            title: widget.title,
            subtitle: widget.subtitle,
            icon: widget.icon,
          ),
        ),
      ),
    );
  }
}

/// Photo analysis overlay: image + gradient shimmer + progress panel.
class MunchPhotoAnalysisLoader extends StatefulWidget {
  const MunchPhotoAnalysisLoader({
    required this.image,
    required this.title,
    super.key,
    this.subtitle,
  });

  final Widget image;
  final String title;
  final String? subtitle;

  @override
  State<MunchPhotoAnalysisLoader> createState() => _MunchPhotoAnalysisLoaderState();
}

class _MunchPhotoAnalysisLoaderState extends State<MunchPhotoAnalysisLoader>
    with SingleTickerProviderStateMixin {
  final _progressController = MunchSimulatedProgressController();
  late final AnimationController _scanLine;
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    _progressController.onChanged = (value) {
      if (mounted) setState(() => _progress = value);
    };
    _progressController.start();
    _scanLine = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _progressController.dispose();
    _scanLine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MunchShimmerGradientBackground(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(child: widget.image),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    Colors.black.withValues(alpha: 0.55),
                  ],
                ),
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _scanLine,
            builder: (context, _) {
              return Align(
                alignment: Alignment(0, -1 + _scanLine.value * 2),
                child: Container(
                  height: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0),
                        Colors.white.withValues(alpha: 0.85),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.55),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: MunchProgressLoadingPanel(
                progress: _progress,
                title: widget.title,
                subtitle: widget.subtitle,
                icon: Icons.document_scanner_outlined,
                lightStyle: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
