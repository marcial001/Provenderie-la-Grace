import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';

/// Animated Splash Screen displaying the 3D and 2D logos of Provenderie La Grâce.
///
/// Duration: ~2.4 seconds.
/// Supports both light and dark mode automatically.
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
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeInAnimation;
  late final Animation<double> _morphAnimation; // 3D -> 2D crossfade
  late final Animation<double> _fadeOutAnimation;

  @override
  void initState() {
    super.initState();
    if (widget.skipAnimation) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onFinish());
      return;
    }

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    // 0.0 -> 0.40: 3D logo scales and fades in smoothly
    _fadeInAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
      ),
    );

    // 0.45 -> 0.75: Morph/crossfade from 3D to crisp 2D logo
    _morphAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.45, 0.75, curve: Curves.easeInOut),
      ),
    );

    // 0.88 -> 1.0: Subtle fade out before transitioning
    _fadeOutAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.90, 1.0, curve: Curves.easeIn),
      ),
    );

    _controller.forward().then((_) {
      if (mounted) {
        widget.onFinish();
      }
    });
  }

  @override
  void dispose() {
    if (!widget.skipAnimation) {
      _controller.dispose();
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
        isDark ? const Color(0xFF091410) : const Color(0xFFF9FBF9);
    final Color bgGradientEnd =
        isDark ? const Color(0xFF020705) : const Color(0xFFE8F3EB);
    final Color titleColor = isDark ? Colors.white : AppColors.primary;
    final Color subtitleColor =
        isDark ? const Color(0xFFA7F3D0) : const Color(0xFF065F46);

    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? child) {
          return Opacity(
            opacity: _fadeOutAnimation.value,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: <Color>[bgGradientStart, bgGradientEnd],
                ),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Spacer(),

                    // Animated Logo Container
                    Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Opacity(
                        opacity: _fadeInAnimation.value,
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            // Soft ambient halo glow
                            Container(
                              width: 160,
                              height: 160,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: AppColors.primary.withValues(
                                      alpha: isDark ? 0.45 : 0.25,
                                    ),
                                    blurRadius: 40,
                                    spreadRadius: 10,
                                  ),
                                ],
                              ),
                            ),

                            // Layer 1: 3D Glossy Logo (fades out during morph)
                            Opacity(
                              opacity: (1.0 - _morphAnimation.value).clamp(0.0, 1.0),
                              child: Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: const <BoxShadow>[
                                    BoxShadow(
                                      color: Color(0x33000000),
                                      blurRadius: 16,
                                      offset: Offset(0, 8),
                                    ),
                                  ],
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.asset(
                                  'assets/images/logo/logo_3d.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),

                            // Layer 2: 2D Crisp Vector Logo (fades in during morph)
                            Opacity(
                              opacity: _morphAnimation.value.clamp(0.0, 1.0),
                              child: Container(
                                width: 140,
                                height: 140,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: const <BoxShadow>[
                                    BoxShadow(
                                      color: Color(0x2E000000),
                                      blurRadius: 16,
                                      offset: Offset(0, 6),
                                    ),
                                  ],
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.asset(
                                  'assets/images/logo/logo_2d.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // App Title & Tagline with fade in
                    Opacity(
                      opacity: _fadeInAnimation.value,
                      child: Column(
                        children: <Widget>[
                          Text(
                            'Provenderie La Grâce',
                            style: AppText.screenTitle.copyWith(
                              color: titleColor,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Alimentation Animale & Nutrition',
                            style: AppText.caption.copyWith(
                              color: subtitleColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // Minimal animated bottom progress line
                    Opacity(
                      opacity: _fadeInAnimation.value,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 32),
                        child: SizedBox(
                          width: 120,
                          height: 3,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: LinearProgressIndicator(
                              value: _controller.value,
                              backgroundColor: isDark
                                  ? const Color(0xFF1B382B)
                                  : const Color(0xFFD1E7DD),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.accent,
                              ),
                            ),
                          ),
                        ),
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
}
