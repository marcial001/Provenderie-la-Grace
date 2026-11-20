import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';


/// Video-based Animated Splash Screen for Provenderie La Grâce.
///
/// Loads the MP4 video from `assets/video/splash.mp4`.
/// Plays the entire 10-second video accelerated to fit seamlessly into ~3 seconds.
/// Automatically handles smooth crossfade exit and test fallbacks.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinish,
    this.skipAnimation = false,
    this.targetDuration = const Duration(milliseconds: 3000),
  });

  /// Callback when splash video completes.
  final VoidCallback onFinish;

  /// If true, immediately triggers [onFinish] without playing (ideal for tests).
  final bool skipAnimation;

  /// Target duration to play the complete video (default: 3 seconds).
  final Duration targetDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  VideoPlayerController? _controller;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  bool _isInitialized = false;
  bool _hasError = false;
  Timer? _playbackTimer;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    if (widget.skipAnimation) {
      WidgetsBinding.instance.addPostFrameCallback((_) => widget.onFinish());
      return;
    }

    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      debugPrint('[SplashScreen] Loading assets/video/splash.mp4...');
      final VideoPlayerController controller =
          VideoPlayerController.asset('assets/video/splash.mp4');

      _controller = controller;
      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      final Duration videoDuration = controller.value.duration;
      // Calculate speed so the entire video plays within widget.targetDuration
      final double targetMs = widget.targetDuration.inMilliseconds.toDouble();
      final double videoMs = videoDuration.inMilliseconds.toDouble();
      final double calculatedSpeed = (videoMs / targetMs).clamp(1.0, 4.0);

      debugPrint(
        '[SplashScreen] Video loaded successfully (${videoDuration.inSeconds}s). Playing at ${calculatedSpeed.toStringAsFixed(2)}x speed.',
      );

      await controller.setPlaybackSpeed(calculatedSpeed);
      await controller.setVolume(1.0);
      await controller.play();

      setState(() {
        _isInitialized = true;
      });

      // Schedule smooth finish when video finishes
      _playbackTimer = Timer(widget.targetDuration, () {
        _startExitTransition();
      });
    } catch (e, st) {
      debugPrint('[SplashScreen] Video playback error: $e\n$st');
      // In headless test environments or if codec unsupported, fallback gracefully
      if (mounted) {
        setState(() {
          _hasError = true;
        });
        _playbackTimer = Timer(widget.targetDuration, () {
          _startExitTransition();
        });
      }
    }
  }

  void _startExitTransition() {
    if (!mounted) return;
    _fadeController.forward().then((_) {
      if (mounted) {
        widget.onFinish();
      }
    });
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    _controller?.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.skipAnimation) {
      return const SizedBox.shrink();
    }

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor = isDark ? const Color(0xFF030A07) : const Color(0xFF047857);

    return Scaffold(
      backgroundColor: bgColor,
      body: AnimatedBuilder(
        animation: _fadeAnimation,
        builder: (BuildContext context, Widget? child) {
          return Opacity(
            opacity: _fadeAnimation.value,
            child: child,
          );
        },
        child: SizedBox.expand(
          child: _isInitialized && _controller != null && !_hasError
              ? FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _controller!.value.size.width > 0
                        ? _controller!.value.size.width
                        : 1080,
                    height: _controller!.value.size.height > 0
                        ? _controller!.value.size.height
                        : 1920,
                    child: VideoPlayer(_controller!),
                  ),
                )
              : _buildFallbackView(isDark),
        ),
      ),
    );
  }

  /// Fallback placeholder while loading or in environments without native video decoding
  Widget _buildFallbackView(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.2,
          colors: isDark
              ? const <Color>[Color(0xFF091410), Color(0xFF020705)]
              : const <Color>[Color(0xFF065F46), Color(0xFF047857)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 20,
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
            const SizedBox(height: 24),
            const Text(
              'Provenderie La Grâce',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Alimentation Animale & Nutrition',
              style: TextStyle(
                color: Color(0xFFA7F3D0),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
