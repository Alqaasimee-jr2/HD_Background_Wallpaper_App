# Architectural Plan: Branded Animated Splash Screen (Milestone 2 - R2)

**Architect**: `explorer_m2_2`  
**Date**: 2026-10-15  
**Target File**: `lib/presentation/screens/splash_screen.dart`  
**Requirement**: Milestone 2 (R2) — Branded Animated Splash Screen with Fluid Loading Transitions  
**Project Root**: `C:\Users\DELL\.gemini\antigravity\scratch\HD_Background_Wallpaper_App`  

---

## 1. Executive Summary & Design Overview

This architectural plan delivers the complete specification and production-grade implementation blueprint for the **Branded Animated Splash Screen** (`lib/presentation/screens/splash_screen.dart`).

The splash screen serves as the cinematic entry point for **HD Wallpaper Studio 4K**, transforming app startup from a cold loader into a fluid, branded experience. During its smooth 1.4-second animation sequence, the app conducts parallel asynchronous initialization of `WallpaperController`, `ThemeController`, and `WallpaperSettingsController`, guaranteeing that when the UI transitions to `HomeShellScreen`, all 900 offline wallpapers, cloud streams, user favorites, themes, and preferences are fully loaded with zero UI stutter.

### Key Architectural Pillars:
1. **Glowing Geometric Aperture Branding**: A custom mathematical camera iris aperture with interlocking geometric blades, illuminated by a radiant linear gradient from **Electric Indigo (`#6C63FF`)** to **Cyber Cyan (`#00E5FF`)** with dual-layer neon shadow diffusion.
2. **Typography & Shimmer Dynamics**: Prominent **"HD Wallpaper Studio 4K"** title with a sweeping gradient shimmer shader mask, paired with the crisp **"Curated Ultra HD & 4K Wallpaper Experience"** subtitle.
3. **1.4s Staggered Animation Engine**: Choreographed multi-stage curve hierarchy governing scale (`Curves.easeOutBack`), opacity fade-in, aperture dilation, subtle rotation, and radiant breathing glow pulse.
4. **Parallel Async Controller Initialization**: Concurrent execution of `WallpaperController.initialize()`, `ThemeController.initialize()`, and `WallpaperSettingsController.initialize()` via `Future.wait`, synchronized with the animation completion future.
5. **Zero-Lag Testability (`skipAnimation`)**: Instantaneous bypass parameter (`skipAnimation = false` by default, `true` in test harnesses) driving animation tickers to completion immediately to maintain sub-second widget test runs.

---

## 2. Visual & Branding Specifications

### 2.1 Color Palette & Radiant Gradients
- **Primary Electric Indigo**: `Color(0xFF6C63FF)`
- **Secondary Cyber Cyan**: `Color(0xFF00E5FF)`
- **Deep Obsidian Canvas**: `Color(0xFF06080D)` (ensures high dynamic contrast for AMOLED displays)
- **Deep Surface Elevation**: `Color(0xFF111520)`
- **Subtitle Slate**: `Color(0xFF94A3B8)`
- **Radiant Gradient Spec**:
  ```dart
  const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6C63FF), Color(0xFF00E5FF)],
  )
  ```

### 2.2 Geometric Aperture Construction
The aperture logo represents lens precision and 4K visual clarity:
- **Geometry**: 6 geometric iris blades arranged symmetrically around a central circular core.
- **Dynamic Dilation**: As the animation advances, the blade angle and radius expand outward, simulating a camera lens opening from a pinhole to an open aperture.
- **Dual-Layer Neon Glow**:
  - *Layer 1 (Outer Ambient Diffusion)*: Radius 48px, spread 4px, color `Color(0x556C63FF)`.
  - *Layer 2 (Inner High-Intensity Neon Core)*: Radius 24px, spread 1px, color `Color(0x9900E5FF)`.
  - *Layer 3 (Specular Lens Center)*: Radius 12px, color `Color(0xCC00E5FF)`.

### 2.3 Typography & Shimmer Effects
- **Main Title**:
  - Text: `HD Wallpaper Studio 4K`
  - Style: `TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Colors.white)`
  - ShaderMask Shimmer: A sweeping `LinearGradient` mask moving from left to right (`-1.0` to `2.0` in animation coordinate space) to cast a subtle metallic light reflection across the letters.
- **Subtitle**:
  - Text: `Curated Ultra HD & 4K Wallpaper Experience`
  - Style: `TextStyle(fontSize: 13, fontWeight: FontWeight.w400, letterSpacing: 0.6, color: Color(0xFF94A3B8))`
- **Engine Status Indicator**:
  - Animated glowing micro-bar (width: 140, height: 2.5) with radiant gradient sweep.
  - Footnote: `v2.0 • 900+ Offline & Cloud Wallpapers` in `Color(0xFF64748B)`.

---

## 3. Choreographed Animation Architecture

The master animation runs for **1400 milliseconds (1.4s)**, controlled by a single `AnimationController` and divided into staggered intervals:

| Interval | Time (ms) | Animation Component | Curve | Description |
|---|---|---|---|---|
| `0.00 – 0.35` | 0 – 490ms | `_fadeAnimation` | `Curves.easeIn` | Whole screen and aperture opacity 0.0 -> 1.0 |
| `0.00 – 0.45` | 0 – 630ms | `_scaleAnimation` | `Curves.easeOutBack` | Aperture scale 0.72 -> 1.0 with subtle overshoot |
| `0.10 – 0.60` | 140 – 840ms | `_apertureDilation` | `Curves.easeOutCubic` | Aperture blades expand from closed to open (0.1 -> 1.0) |
| `0.05 – 0.75` | 70 – 1050ms | `_rotationAnimation` | `Curves.easeInOutCubic` | Aperture rotates smoothly by +25° (0.0 -> 0.44 rad) |
| `0.25 – 0.60` | 350 – 840ms | `_textFadeAnimation` | `Curves.easeOut` | Title and subtitle fade in with upward slide (12px -> 0px) |
| `0.30 – 0.80` | 420 – 1120ms | `_glowPulseAnimation`| `Curves.easeInOut` | Glow spread and blur breathe in and out (0.5 -> 1.0 -> 0.8) |
| `0.35 – 0.85` | 490 – 1190ms | `_shimmerAnimation` | `Curves.easeInOutSine` | Shimmer gradient sweeps across title text (-1.0 -> 2.0) |
| `0.85 – 1.00` | 1190 – 1400ms| `_settleAnimation` | `Curves.easeIn` | Final stability check before route pushReplacement |

### Test Acceleration Mode (`skipAnimation: true`)
When `skipAnimation` is enabled:
- `_animController.duration = Duration.zero`.
- The controller instantly reaches value `1.0`.
- All intervals evaluate immediately to their terminal states.
- Asynchronous controller initialization is awaited without ticker delay.
- Eliminates test timeouts and test stalls in CI environments.

---

## 4. Parallel Async Initialization Architecture

### 4.1 Dependency Orchestration
The splash screen takes three controllers and initializers:
```dart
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
  final dynamic settingsController; // WallpaperSettingsController? for M2/M3 compatibility
  final bool skipAnimation;
  final VoidCallback? onInitialized;
  final WidgetBuilder? homeBuilder;
```

### 4.2 Synchronization Lifecycle
```dart
Future<void> _runStartupSequence() async {
  // 1. Launch visual animation future
  final animFuture = widget.skipAnimation
      ? Future<void>.value()
      : _animController.forward();

  // 2. Launch controller initialization futures concurrently
  final initFuture = _initializeControllers();

  // 3. Await both visual completion AND data readiness
  await Future.wait([animFuture, initFuture]);

  if (!mounted) return;

  // 4. Fire completion callback for unit/widget tests
  widget.onInitialized?.call();

  // 5. Route transition into main shell
  _navigateToHome();
}
```

### 4.3 Controller Invariant Guarding
1. **`WallpaperController.initialize()`**:
   Loads 900 offline wallpapers, cloud feeds, user favorites, and custom folders. Guarded with `if (!widget.controller.isInitialized)`.
2. **`ThemeController.initialize()`**:
   Loads persisted theme mode and seed color. Handled safely whether called via future or already initialized during startup.
3. **`WallpaperSettingsController.initialize()`**:
   Loads persisted grid density, download quality, and launch tab. Checked dynamically to allow clean compilation before and after Milestone 3 implementation.

---

## 5. Complete Widget Implementation Code

Here is the exact code for `lib/presentation/screens/splash_screen.dart`:

```dart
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
        'HD Wallpaper Studio 4K',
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
```

---

## 6. Integration Blueprint with `main.dart`

To cleanly integrate `SplashScreen` into the app's root structure:

```dart
// lib/main.dart modifications
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF06080D),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final controller = WallpaperController();
  final themeController = ThemeController();

  // Note: Heavy async controller loading is now handled during the branded
  // splash animation rather than blocking the main thread before runApp.
  runApp(HDWallpaperStudioApp(
    controller: controller,
    themeController: themeController,
  ));
}

class HDWallpaperStudioApp extends StatelessWidget {
  const HDWallpaperStudioApp({
    super.key,
    required this.controller,
    required this.themeController,
    this.skipSplashAnimation = false,
  });

  final WallpaperController controller;
  final ThemeController themeController;
  final bool skipSplashAnimation;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        final seedColor = themeController.seedColor;

        final darkScheme = ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
          primary: seedColor,
          surface: const Color(0xFF111520),
        );

        final lightScheme = ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
          primary: seedColor,
          surface: Colors.white,
        );

        return MaterialApp(
          title: 'HD Wallpaper Studio 4K',
          debugShowCheckedModeBanner: false,
          themeMode: themeController.themeMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF0F2F5),
            colorScheme: lightScheme,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF06080D),
            colorScheme: darkScheme,
          ),
          home: SplashScreen(
            controller: controller,
            themeController: themeController,
            skipAnimation: skipSplashAnimation,
          ),
        );
      },
    );
  }
}
```

---

## 7. Verification Method & Test Suite Alignment

### 7.1 Independent Verification Commands
```bash
# Verify static analysis passes with zero warnings
flutter analyze

# Verify complete test suite execution
flutter test

# Execute targeted R2 splash widget tests
flutter test test/e2e/tier1_feature_test.dart
flutter test test/e2e/tier4_scenario_test.dart
```

### 7.2 Dedicated Splash Screen Test Spec (`test/splash_screen_test.dart`)
```dart
testWidgets('SplashScreen renders geometric aperture, titles, and executes transition', (tester) async {
  final controller = WallpaperController();
  final themeController = ThemeController();
  var notified = false;

  await tester.pumpWidget(
    MaterialApp(
      home: SplashScreen(
        controller: controller,
        themeController: themeController,
        skipAnimation: false,
        onInitialized: () => notified = true,
      ),
    ),
  );

  // 1. Initial State verification
  expect(find.text('HD Wallpaper Studio 4K'), findsOneWidget);
  expect(find.text('Curated Ultra HD & 4K Wallpaper Experience'), findsOneWidget);
  expect(find.byType(CustomPaint), findsWidgets);
  expect(notified, isFalse);

  // 2. Advance time through animation window
  await tester.pump(const Duration(milliseconds: 700));
  expect(notified, isFalse);

  await tester.pump(const Duration(milliseconds: 800));
  await tester.pumpAndSettle();

  // 3. Terminal State verification
  expect(notified, isTrue);
  expect(controller.isInitialized, isTrue);
});
```

### 7.3 Test Compatibility Safeguards
- In `test/widget_test.dart`, line 27:
  When mounting `HDWallpaperStudioApp`, pass `skipSplashAnimation: true` or test `HomeShellScreen` directly to prevent blocking on the 1.4s splash animation when asserting home feed widgets.
