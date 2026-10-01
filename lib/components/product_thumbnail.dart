import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_spacing.dart';

/// Square product thumbnail with a drawn feed-sack illustration.
///
/// Drawing the sack in code avoids shipping image assets and keeps the look
/// identical across devices while staying fully offline.
class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail({super.key, required this.product, this.size = 56});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: product.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: product.accent.withValues(alpha: 0.20)),
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(size * 0.15),
              child: CustomPaint(
                painter: _FeedBagPainter(color: product.accent),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: size * 0.16,
            child: Text(
              product.monogram,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: size * 0.26,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints a stylised, tied feed sack.
class _FeedBagPainter extends CustomPainter {
  const _FeedBagPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final Path neck = Path()
      ..moveTo(w * 0.38, h * 0.08)
      ..lineTo(w * 0.62, h * 0.08)
      ..lineTo(w * 0.56, h * 0.32)
      ..lineTo(w * 0.44, h * 0.32)
      ..close();
    canvas.drawPath(neck, paint);

    final RRect body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.30, w * 0.72, h * 0.64),
      Radius.circular(w * 0.14),
    );
    canvas.drawRRect(body, paint);

    final Paint band = Paint()..color = Colors.white.withValues(alpha: 0.30);
    final RRect stripe = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.52, w * 0.72, h * 0.07),
      Radius.circular(w * 0.02),
    );
    canvas.drawRRect(stripe, band);
  }

  @override
  bool shouldRepaint(_FeedBagPainter oldDelegate) => oldDelegate.color != color;
}
