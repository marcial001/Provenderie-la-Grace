import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// An interactive eye SVG vector toggle icon for showing and hiding sensitive sales figures.
///
/// Renders an SVG-style vector eye (open eye with pupil when visible,
/// closed/slashed eye when hidden) with tactile touch feedback and tooltip.
class SalesEyeToggle extends StatelessWidget {
  const SalesEyeToggle({
    super.key,
    required this.isVisible,
    required this.onToggle,
    this.color,
    this.size = 18.0,
    this.tooltip,
  });

  /// Whether the sales figures are currently visible.
  final bool isVisible;

  /// Callback fired when the eye icon is tapped.
  final VoidCallback onToggle;

  /// Icon stroke and fill color. Defaults to [AppColors.textMuted].
  final Color? color;

  /// Dimensions of the eye icon in pixels.
  final double size;

  /// Optional override for the accessibility tooltip.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final Color iconColor = color ?? AppColors.textMuted;
    final String tip = tooltip ??
        (isVisible
            ? 'Masquer les chiffres de ventes'
            : 'Afficher les chiffres de ventes');

    return Tooltip(
      message: tip,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: SizedBox(
              width: size,
              height: size,
              child: CustomPaint(
                painter: _EyeSvgPainter(
                  isVisible: isVisible,
                  color: iconColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom vector painter drawing crisp SVG-equivalent eye paths.
class _EyeSvgPainter extends CustomPainter {
  const _EyeSvgPainter({
    required this.isVisible,
    required this.color,
  });

  final bool isVisible;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint outlinePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Paint pupilPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Outer eye contour (smooth almond curve)
    final Path eyePath = Path();
    eyePath.moveTo(w * 0.08, h * 0.50);
    // Upper lid
    eyePath.quadraticBezierTo(w * 0.50, h * 0.12, w * 0.92, h * 0.50);
    // Lower lid
    eyePath.quadraticBezierTo(w * 0.50, h * 0.88, w * 0.08, h * 0.50);
    eyePath.close();

    canvas.drawPath(eyePath, outlinePaint);

    if (isVisible) {
      // Open eye pupil: center circle + inner iris ring
      canvas.drawCircle(Offset(w * 0.50, h * 0.50), h * 0.22, pupilPaint);
    } else {
      // Obscured eye pupil (smaller pupil + diagonal slash)
      canvas.drawCircle(
        Offset(w * 0.50, h * 0.50),
        h * 0.18,
        Paint()
          ..color = color.withValues(alpha: 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );

      // Slash line across the eye
      final Paint slashPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(w * 0.12, h * 0.88),
        Offset(w * 0.88, h * 0.12),
        slashPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EyeSvgPainter oldDelegate) {
    return oldDelegate.isVisible != isVisible || oldDelegate.color != color;
  }
}
