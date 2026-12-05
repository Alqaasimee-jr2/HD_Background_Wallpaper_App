import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../state/theme_controller.dart';
import '../state/wallpaper_controller.dart';
import 'home_shell_screen.dart';

/// Branded animated splash screen for HD Wallpaper Studio 4K.
///
/// Features:
/// - Mathematically drawn geometric camera aperture branding.
/// - Radiant linear gradient (#6C63FF to #00E5FF) with multi-layer neon glow.
/// - Fluid scale, fade, aperture dilation, and text shimmer animations (1.4s).
/// - Parallel async initialization of WallpaperController, ThemeController,
///   and optional WallpaperSettingsController.
/// - `skipAnimation` parameter for zero-latency testability.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.controller,
    required this.themeController,
    this.settingsController,
    this.skipAnimation = false,
    this.onInitialized,
    this.homeBuilder,
  });

  final WallpaperController controller;
  final ThemeController themeController;
  final dynamic settingsController;
  final bool skipAnimation;
  final VoidCallback? onInitialized;
  final WidgetBuilder? homeBuilder;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _apertureDilationAnimation;
  late final Animation<double> _apertureRotationAnimation;
  late final Animation<double> _glowPulseAnimation;
  late final Animation<double> _shimmerAnimation;
  late final Animation<double> _textFadeAnimation;
  late final Animation<Offset> _textSlideAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _runStartupSequence();
  }

  void _setupAnimations() {
    final duration = widget.skipAnimation
        ? Duration.zero
        : const Duration(milliseconds: 1400);

    _animController = AnimationController(
      vsync: this,
      duration: duration,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.0, 0.35, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
      ),
    );

    _apertureDilationAnimation = Tween<double>(begin: 0.15, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.10, 0.60, curve: Curves.easeOutCubic),
      ),
    );

    _apertureRotationAnimation = Tween<double>(begin: -0.25, end: 0.20).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.05, 0.75, curve: Curves.easeInOutCubic),
      ),
    );

    _glowPulseAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.4, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 0.8)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 50,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.30, 0.80),
      ),
    );

    _shimmerAnimation = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.35, 0.85, curve: Curves.easeInOutSine),
      ),
    );

    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.25, 0.60, curve: Curves.easeOut),
      ),
    );

    _textSlideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.25, 0.60, curve: Curves.easeOutCubic),
      ),
    );
  }

  Future<void> _runStartupSequence() async {
    final animFuture = widget.skipAnimation
        ? Future<void>.value()
        : _animController.forward();

    final initFuture = _initializeControllers();

    await Future.wait([animFuture, initFuture]);

    if (!mounted) return;

    widget.onInitialized?.call();

    _navigateToHome();
  }

  Future<void> _initializeControllers() async {
    final futures = <Future<void>>[];

    if (!widget.controller.isInitialized) {
      futures.add(widget.controller.initialize());
    }

    if (!widget.themeController.isInitialized) {
      final dynamic tc = widget.themeController;
      try {
        final res = tc.initialize();
        if (res is Future) futures.add(res as Future<void>);
      } catch (_) {}
    }

    if (widget.settingsController != null) {
      final dynamic sc = widget.settingsController;
      try {
        if (!sc.isInitialized) {
          final res = sc.initialize();
          if (res is Future) futures.add(res as Future<void>);
        }
      } catch (_) {}
    }

    if (futures.isNotEmpty) {
      await Future.wait(futures);
    }
  }

  void _navigateToHome() {
    if (!mounted) return;

    final navigator = Navigator.maybeOf(context);
    if (navigator == null) return;

    final targetWidget = widget.homeBuilder != null
        ? widget.homeBuilder!(context)
        : HomeShellScreen(
            controller: widget.controller,
            themeController: widget.themeController,
            settingsController: widget.settingsController,
          );

    navigator.pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: widget.skipAnimation
            ? Duration.zero
            : const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) => targetWidget,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const bgDark = Color(0xFF06080D);

    return Scaffold(
      backgroundColor: bgDark,
      body: Stack(
        children: [
          // Ambient Radial Vignette Background
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: [
                    const Color(0xFF6C63FF).withValues(alpha: 0.12),
                    Colors.transparent,
                    bgDark.withValues(alpha: 0.95),
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),

          // Central Branding Content
          Center(
            child: AnimatedBuilder(
              animation: _animController,
              builder: (context, child) {
                return Opacity(
                  opacity: widget.skipAnimation ? 1.0 : _fadeAnimation.value,
                  child: Transform.scale(
                    scale: widget.skipAnimation ? 1.0 : _scaleAnimation.value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Glowing Geometric Aperture
                        _buildApertureLogo(),

                        const SizedBox(height: 32),

                        // Title with Shimmer ShaderMask
                        SlideTransition(
                          position: widget.skipAnimation
                              ? const AlwaysStoppedAnimation(Offset.zero)
                              : _textSlideAnimation,
                          child: FadeTransition(
                            opacity: widget.skipAnimation
                                ? const AlwaysStoppedAnimation(1.0)
                                : _textFadeAnimation,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildShimmerTitle(),
                                const SizedBox(height: 10),
                                _buildSubtitle(),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 48),

                        // Animated Micro Loading Bar
                        _buildLoadingProgress(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom Version Badge
          Positioned(
            left: 0,
            right: 0,
            bottom: 32,
            child: Center(
              child: Text(
                'v2.0 • 900+ Ultra HD & Cloud Wallpapers',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApertureLogo() {
    final glowIntensity =
        widget.skipAnimation ? 1.0 : _glowPulseAnimation.value;
    final dilation =
        widget.skipAnimation ? 1.0 : _apertureDilationAnimation.value;
    final rotation =
        widget.skipAnimation ? 0.0 : _apertureRotationAnimation.value;

    return Container(
      width: 128,
      height: 128,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          // Outer Radiant Ambient Glow
          BoxShadow(
            color: const Color(0xFF6C63FF)
                .withValues(alpha: 0.35 * glowIntensity),
            blurRadius: 48 * glowIntensity,
            spreadRadius: 4 * glowIntensity,
          ),
          // Inner Cyber Cyan Neon Core
          BoxShadow(
            color: const Color(0xFF00E5FF)
                .withValues(alpha: 0.60 * glowIntensity),
            blurRadius: 24 * glowIntensity,
            spreadRadius: 1 * glowIntensity,
          ),
        ],
      ),
      child: Transform.rotate(
        angle: rotation,
        child: CustomPaint(
          size: const Size(128, 128),
          painter: _GeometricAperturePainter(
            dilation: dilation,
            glowIntensity: glowIntensity,
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerTitle() {
    final shimmerPos =
        widget.skipAnimation ? 0.5 : _shimmerAnimation.value;

    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) {
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: const [
            Colors.white,
            Color(0xFFE0E7FF),
            Color(0xFF00E5FF),
            Color(0xFFE0E7FF),
            Colors.white,
          ],
          stops: [
            math.max(0.0, shimmerPos - 0.4),
            math.max(0.0, shimmerPos - 0.2),
            shimmerPos.clamp(0.0, 1.0),
            math.min(1.0, shimmerPos + 0.2),
            math.min(1.0, shimmerPos + 0.4),
          ],
        ).createShader(bounds);
      },
      child: const Text(
        'N3R- WALLPAPERS',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return const Text(
      'Curated Ultra HD & 4K Wallpaper Experience',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.6,
        color: Color(0xFF94A3B8),
      ),
    );
  }

  Widget _buildLoadingProgress() {
    return Container(
      width: 140,
      height: 3,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(2),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final progress =
              widget.skipAnimation ? 1.0 : _animController.value;
          return Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: constraints.maxWidth * progress,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF00E5FF)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00E5FF).withValues(alpha: 0.6),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Custom mathematical camera iris aperture painter.
class _GeometricAperturePainter extends CustomPainter {
  _GeometricAperturePainter({
    required this.dilation,
    required this.glowIntensity,
  });

  final double dilation;
  final double glowIntensity;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer Concentric Ring
    final outerRingPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF6C63FF), Color(0xFF00E5FF)],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    canvas.drawCircle(center, radius - 4, outerRingPaint);

    // Inner Radiant Ring
    final innerRingPaint = Paint()
      ..color = const Color(0xFF00E5FF).withValues(alpha: 0.4 * glowIntensity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, radius - 12, innerRingPaint);

    // 6 Interlocking Aperture Blades
    const bladeCount = 6;
    final innerRadius = (radius * 0.25) + (radius * 0.22 * dilation);
    final outerBladeRadius = radius - 16;

    final bladePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF6C63FF),
          Color(0xFF3B82F6),
          Color(0xFF00E5FF),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;

    final bladeEdgePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (var i = 0; i < bladeCount; i++) {
      final angle = (2 * math.pi / bladeCount) * i;
      final nextAngle = (2 * math.pi / bladeCount) * (i + 1);

      final p1 = Offset(
        center.dx + innerRadius * math.cos(angle),
        center.dy + innerRadius * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + outerBladeRadius * math.cos(angle + 0.35),
        center.dy + outerBladeRadius * math.sin(angle + 0.35),
      );
      final p3 = Offset(
        center.dx + outerBladeRadius * math.cos(nextAngle),
        center.dy + outerBladeRadius * math.sin(nextAngle),
      );

      final bladePath = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(p3.dx, p3.dy)
        ..close();

      canvas.drawPath(bladePath, bladePaint);
      canvas.drawPath(bladePath, bladeEdgePaint);
    }

    // Central Lens Glow Node
    final coreGlowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF00E5FF).withValues(alpha: 0.9 * glowIntensity),
          const Color(0xFF6C63FF).withValues(alpha: 0.2 * glowIntensity),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: innerRadius * 0.8));

    canvas.drawCircle(center, innerRadius * 0.8, coreGlowPaint);
  }

  @override
  bool shouldRepaint(covariant _GeometricAperturePainter oldDelegate) {
    return oldDelegate.dilation != dilation ||
        oldDelegate.glowIntensity != glowIntensity;
  }
}
