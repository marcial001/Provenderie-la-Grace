import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Product photograph with a drawn feed-bag fallback.
///
/// The wireframe points every product at an Unsplash URL. Real shops lose
/// connectivity, and widget tests cannot fetch images at all, so when the photo
/// is missing or fails to load this widget draws a feed sack instead. The
/// layout is therefore identical either way.
class FeedThumbnail extends StatelessWidget {
  const FeedThumbnail({
    super.key,
    required this.product,
    this.size = 80,
    this.borderRadius = 12,
    this.showCode = true,
    this.fit = BoxFit.cover,
  });

  final Product product;

  /// Width and height of the square thumbnail.
  final double size;

  /// Corner radius of the thumbnail.
  final double borderRadius;

  /// Whether to overlay the product's reference code in the corner.
  final bool showCode;

  /// How the image should be inscribed into the box. Defaults to [BoxFit.cover].
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: _image(context),
            ),
          ),
          if (showCode)
            Positioned(
              right: 4,
              bottom: 4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.textPrimary.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  child: Text(
                    product.code,
                    style: AppText.codeChip.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _image(BuildContext context) {
    final String url = product.effectiveImageUrl;
    if (url.isEmpty) {
      return _FeedBagFallback(product: product);
    }
    if (url.startsWith('assets/')) {
      return Image.asset(
        url,
        fit: fit,
        width: size,
        height: size,
        errorBuilder: (
          BuildContext context,
          Object error,
          StackTrace? stackTrace,
        ) =>
            _FeedBagFallback(product: product),
      );
    }
    return Image.network(
      url,
      fit: fit,
      width: size,
      height: size,
      // A frame that fails to arrive must never leave a blank square.
      errorBuilder: (
        BuildContext context,
        Object error,
        StackTrace? stackTrace,
      ) =>
          _FeedBagFallback(product: product),
      loadingBuilder: (
        BuildContext context,
        Widget child,
        ImageChunkEvent? progress,
      ) {
        if (progress == null) {
          return child;
        }
        return _FeedBagFallback(product: product, isLoading: true);
      },
    );
  }
}

/// Painted stand-in for a product photograph: a feed sack with the product's
/// initial, tinted with the category accent.
class _FeedBagFallback extends StatelessWidget {
  const _FeedBagFallback({required this.product, this.isLoading = false});

  final Product product;

  /// Dims the drawing while the real photo is still downloading.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final Color accent = product.accent;
    return CustomPaint(
      painter: _FeedBagPainter(accent: accent, dimmed: isLoading),
      child: Center(
        child: Text(
          product.monogram,
          style: AppText.itemTitle.copyWith(
            color: accent,
            fontSize: 18,
            fontVariations: const <FontVariation>[
              FontVariation('wght', 800),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeedBagPainter extends CustomPainter {
  const _FeedBagPainter({required this.accent, required this.dimmed});

  final Color accent;
  final bool dimmed;

  @override
  void paint(Canvas canvas, Size size) {
    final double opacity = dimmed ? 0.06 : 0.14;
    final Paint fill = Paint()..color = accent.withValues(alpha: opacity);
    final Paint stroke = Paint()
      ..color = accent.withValues(alpha: dimmed ? 0.25 : 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final Rect body = Rect.fromLTWH(
      size.width * 0.22,
      size.height * 0.28,
      size.width * 0.56,
      size.height * 0.56,
    );
    final RRect sack = RRect.fromRectAndCorners(
      body,
      bottomLeft: Radius.circular(size.width * 0.12),
      bottomRight: Radius.circular(size.width * 0.12),
      topLeft: Radius.circular(size.width * 0.04),
      topRight: Radius.circular(size.width * 0.04),
    );
    canvas.drawRRect(sack, fill);
    canvas.drawRRect(sack, stroke);

    // Folded neck of the sack.
    final Rect neck = Rect.fromLTWH(
      size.width * 0.38,
      size.height * 0.18,
      size.width * 0.24,
      size.height * 0.12,
    );
    final RRect neckRRect = RRect.fromRectAndRadius(
      neck,
      Radius.circular(size.width * 0.03),
    );
    canvas.drawRRect(neckRRect, fill);
    canvas.drawRRect(neckRRect, stroke);
  }

  @override
  bool shouldRepaint(_FeedBagPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.dimmed != dimmed;
}
