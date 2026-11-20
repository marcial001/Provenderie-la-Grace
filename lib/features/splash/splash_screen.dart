import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';

/// Dynamic, cinematic animated splash screen for Provenderie La Grâce.
///
/// Features:
/// - 3D Logo entrance with elastic spring & subtle 3D tilt
/// - Expanding ambient pulse halo & floating golden particles
/// - Radiant diagonal light beam / shimmer sweep across the logo
/// - Smooth morph from 3D to crisp 2D brand squircle
/// - Staggered slide & fade for brand typography
/// - Modern glowing progress indicator with accent tip
/// - Seamless zoom-through exit transition
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinish,
    this.skipAnimation = false,
  });

  /// Callback when splash animation completes.
  final VoidCallback onFinish;

  /// If true, immediately triggers [onFinish] without animating (ideal for tests).
  final bool skipAnimation;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _mainController;
  late final AnimationController _pulseController;
  late final AnimationController _particleController;

  // Animations driven by _mainController (Duration: ~2600ms)
  late final Animation<double> _entranceScale;
  late final Animation<double> _entranceOpacity;
  late final Animation<double> _tiltAnimation;
  late final Animation<double> _shimmerProgress;
  late final Animation<double> _morph3DTo2D;
  late final Animation<double> _textSlide;
  late final Animation<double> _textOpacity;
  late final Animation<double> _progressValue;
  late final Animation<double> _exitScale;
  late final Animation<double> _exitOpacity;

  @override
  void initState() {
    super.initState();
    if (widget.skipAnimation) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onFinish());
      return;
    }

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat();

    // 1. Entrance: Elastic overshoot from scale 0.6 -> 1.0
    _entranceScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.38, curve: Curves.easeOutBack),
      ),
    );

    _entranceOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.22, curve: Curves.easeOut),
      ),
    );

    // Subtle 3D tilt angle on entry: tilts forward and settles
    _tiltAnimation = Tween<double>(begin: -0.18, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOutCubic),
      ),
    );

    // 2. Light beam shimmer sweep across the logo (0.35 -> 0.70)
    _shimmerProgress = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.35, 0.70, curve: Curves.easeInOutCubic),
      ),
    );

    // 3. Morph from 3D to 2D with micro-bump (0.46 -> 0.76)
    _morph3DTo2D = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.46, 0.76, curve: Curves.easeInOut),
      ),
    );

    // 4. Staggered brand typography slide up and track (0.28 -> 0.60)
    _textSlide = Tween<double>(begin: 20.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.28, 0.60, curve: Curves.easeOutCubic),
      ),
    );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.28, 0.55, curve: Curves.easeOut),
      ),
    );

    // 5. Sleek progress indicator (0.25 -> 0.90)
    _progressValue = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.25, 0.90, curve: Curves.easeInOut),
      ),
    );

    // 6. Cinematic outro: gentle zoom into the app (0.90 -> 1.0)
    _exitScale = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.90, 1.0, curve: Curves.easeInCubic),
      ),
    );

    _exitOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.92, 1.0, curve: Curves.easeIn),
      ),
    );

    _mainController.forward().then((_) {
      if (mounted) {
        widget.onFinish();
      }
    });
  }

  @override
  void dispose() {
    if (!widget.skipAnimation) {
      _mainController.dispose();
      _pulseController.dispose();
      _particleController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.skipAnimation) {
      return const SizedBox.shrink();
    }

    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // Palette adapting to light / dark theme
    final Color bgGradientStart =
        isDark ? const Color(0xFF071510) : const Color(0xFFFAFCFA);
    final Color bgGradientEnd =
        isDark ? const Color(0xFF020604) : const Color(0xFFE2EFE6);
    final Color titleColor = isDark ? Colors.white : AppColors.primary;
    final Color subtitleColor =
        isDark ? const Color(0xFFA7F3D0) : const Color(0xFF047857);

    return Scaffold(
      body: AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[
          _mainController,
          _pulseController,
          _particleController,
        ]),
        builder: (BuildContext context, Widget? child) {
          final double exitOpacity = _exitOpacity.value;
          final double exitScale = _exitScale.value;
          final double pulseValue = _pulseController.value;

          return Opacity(
            opacity: exitOpacity,
            child: Transform.scale(
              scale: exitScale,
              child: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.1),
                    radius: 1.3,
                    colors: <Color>[bgGradientStart, bgGradientEnd],
                  ),
                ),
                child: Stack(
                  children: <Widget>[
                    // Ambient Particle Layer (floating golden/green dust)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _AmbientParticlesPainter(
                          progress: _particleController.value,
                          isDark: isDark,
                        ),
                      ),
                    ),

                    // Main Foreground Content
                    SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          const Spacer(flex: 3),

                          // Center Animated Logo
                          Center(
                            child: _buildAnimatedLogo(isDark, pulseValue),
                          ),

                          const SizedBox(height: 32),

                          // Brand Typography with staggered spring
                          Transform.translate(
                            offset: Offset(0, _textSlide.value),
                            child: Opacity(
                              opacity: _textOpacity.value,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    'Provenderie La Grâce',
                                    style: AppText.screenTitle.copyWith(
                                      color: titleColor,
                                      fontSize: 25,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.4,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Container(
                                        width: 16,
                                        height: 1.5,
                                        color: AppColors.accent,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Alimentation Animale & Nutrition',
                                        style: AppText.caption.copyWith(
                                          color: subtitleColor,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.3,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        width: 16,
                                        height: 1.5,
                                        color: AppColors.accent,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const Spacer(flex: 3),

                          // Modern animated glowing progress line
                          Opacity(
                            opacity: _textOpacity.value,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 36),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  SizedBox(
                                    width: 140,
                                    height: 3.5,
                                    child: Stack(
                                      children: <Widget>[
                                        // Track background
                                        Container(
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? const Color(0xFF132C21)
                                                : const Color(0xFFCEE4D6),
                                            borderRadius:
                                                BorderRadius.circular(2),
                                          ),
                                        ),
                                        // Filled progress bar
                                        FractionallySizedBox(
                                          widthFactor: _progressValue.value,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              gradient: const LinearGradient(
                                                colors: <Color>[
                                                  AppColors.primary,
                                                  AppColors.accent,
                                                ],
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                              boxShadow: const <BoxShadow>[
                                                BoxShadow(
                                                  color: AppColors.accent,
                                                  blurRadius: 6,
                                                  spreadRadius: 1,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds the composite 3D/2D logo with pulsing ripples and light sweep shimmer
  Widget _buildAnimatedLogo(bool isDark, double pulseValue) {
    final double entranceScale = _entranceScale.value;
    final double entranceOpacity = _entranceOpacity.value;
    final double tiltAngle = _tiltAnimation.value;
    final double morphValue = _morph3DTo2D.value;
    final double shimmerPos = _shimmerProgress.value;

    return Transform.scale(
      scale: entranceScale,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001) // perspective
          ..rotateX(tiltAngle),
      child: Opacity(
        opacity: entranceOpacity,
        child: SizedBox(
          width: 170,
          height: 170,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              // 1. Expanding pulse ripple 1
              Opacity(
                opacity: (1.0 - pulseValue) * 0.45,
                child: Container(
                  width: 140 + (pulseValue * 50),
                  height: 140 + (pulseValue * 50),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.6),
                      width: 1.5,
                    ),
                  ),
                ),
              ),

              // 2. Expanding pulse ripple 2
              Opacity(
                opacity: (1.0 - ((pulseValue + 0.5) % 1.0)) * 0.35,
                child: Container(
                  width: 140 + (((pulseValue + 0.5) % 1.0) * 45),
                  height: 140 + (((pulseValue + 0.5) % 1.0) * 45),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.5),
                      width: 1.2,
                    ),
                  ),
                ),
              ),

              // 3. Central ambient glowing halo
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppColors.primary.withValues(
                        alpha: isDark ? 0.55 : 0.28,
                      ),
                      blurRadius: 36,
                      spreadRadius: 8,
                    ),
                    BoxShadow(
                      color: AppColors.accent.withValues(
                        alpha: isDark ? 0.35 : 0.20,
                      ),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
              ),

              // 4. Logo Container with Light Sweep Shimmer
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Container(
                  width: 136,
                  height: 136,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x38000000),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      // Layer A: 3D Glossy Logo (fades out during morph)
                      Opacity(
                        opacity: (1.0 - morphValue).clamp(0.0, 1.0),
                        child: Image.asset(
                          'assets/images/logo/logo_3d.png',
                          fit: BoxFit.cover,
                        ),
                      ),

                      // Layer B: 2D Crisp Vector Squircle (fades in during morph)
                      Opacity(
                        opacity: morphValue.clamp(0.0, 1.0),
                        child: Image.asset(
                          'assets/images/logo/logo_2d.png',
                          fit: BoxFit.cover,
                        ),
                      ),

                      // Layer C: Radiant Light Beam Sweep (Shimmer)
                      if (shimmerPos > -0.8 && shimmerPos < 1.8)
                        CustomPaint(
                          painter: _ShimmerSweepPainter(progress: shimmerPos),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  }
}

/// Paints a luminous diagonal light beam that sweeps across the logo
class _ShimmerSweepPainter extends CustomPainter {
  const _ShimmerSweepPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final double sweepX = size.width * progress;
    final Paint paint = Paint()
      ..shader = LinearGradient(
        begin: const Alignment(-1.0, -1.0),
        end: const Alignment(1.0, 1.0),
        colors: <Color>[
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.15),
          Colors.white.withValues(alpha: 0.55),
          Colors.white.withValues(alpha: 0.15),
          Colors.white.withValues(alpha: 0.0),
        ],
        stops: const <double>[0.0, 0.35, 0.5, 0.65, 1.0],
      ).createShader(
        Rect.fromLTWH(sweepX - 60, -20, 120, size.height + 40),
      )
      ..blendMode = BlendMode.screen;

    canvas.save();
    canvas.rotate(-0.25);
    canvas.drawRect(
      Rect.fromLTWH(-size.width, -size.height, size.width * 3, size.height * 3),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ShimmerSweepPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Paints soft floating ambient golden and emerald embers/particles
class _AmbientParticlesPainter extends CustomPainter {
  const _AmbientParticlesPainter({
    required this.progress,
    required this.isDark,
  });

  final double progress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final math.Random random = math.Random(42); // stable seed for smooth drift
    const int particleCount = 18;

    for (int i = 0; i < particleCount; i++) {
      final double baseX = random.nextDouble() * size.width;
      final double speed = 0.5 + random.nextDouble() * 0.8;
      final double radius = 1.2 + random.nextDouble() * 2.2;

      // Particle moves upwards continuously
      final double yOffset = (progress * speed * size.height) % size.height;
      final double y = size.height - yOffset;
      // Slight horizontal sine drift
      final double x = baseX + math.sin((progress * 2 * math.pi) + i) * 12;

      final double opacity =
          (math.sin((y / size.height) * math.pi) * 0.45).clamp(0.0, 1.0);

      final Color color = i.isEven
          ? AppColors.accent.withValues(alpha: opacity * (isDark ? 0.65 : 0.4))
          : AppColors.primary.withValues(alpha: opacity * (isDark ? 0.5 : 0.3));

      final Paint paint = Paint()
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientParticlesPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}
