import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/currency.dart';

/// The red gradient alert banner listing products below their threshold.
///
/// Shows the two most critical references and summarises the rest, matching the
/// wireframe's "Alerte Stock Critique!" block. The wireframe bounces its warning
/// icon forever; that perpetual motion is replaced here with a single fade-in,
/// which reads as an alert without animating for the whole shift.
class CriticalStockBanner extends StatefulWidget {
  const CriticalStockBanner({
    super.key,
    required this.products,
    this.onRestock,
  });

  /// Products at or below their minimum threshold, most critical first.
  final List<Product> products;

  /// Called when the "Restock" pill is tapped; typically opens Inventory.
  final VoidCallback? onRestock;

  /// How many product rows the banner lists before summarising.
  static const int visibleRows = 2;

  @override
  State<CriticalStockBanner> createState() => _CriticalStockBannerState();
}

class _CriticalStockBannerState extends State<CriticalStockBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Product> shown =
        widget.products.take(CriticalStockBanner.visibleRows).toList();
    final int hidden =
        widget.products.length - shown.length;

    return FadeTransition(
      opacity: _controller,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: <Color>[AppColors.alert, AppColors.alertDark],
          ),
          borderRadius: AppRadius.cardBorder,
          border: Border.all(color: AppColors.alertDeep),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.alert.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(AppSpacing.s6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: AppSpacing.s10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'CRITICAL STOCK ALERT!',
                          style: AppText.sectionLabel.copyWith(
                            color: AppColors.alertTint,
                          ),
                        ),
                      ),
                      if (widget.onRestock != null)
                        GestureDetector(
                          onTap: widget.onRestock,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s6,
                              vertical: AppSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                AppRadius.sm,
                              ),
                            ),
                            child: Text(
                              'RESTOCK',
                              style: AppText.codeChip.copyWith(
                                color: AppColors.alertDeep,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  for (final Product product in shown)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s10,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        child: LayoutBuilder(
                          builder: (
                            BuildContext context,
                            BoxConstraints constraints,
                          ) {
                            return Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    product.name,
                                    style: AppText.bodyStrong.copyWith(
                                      color: Colors.white,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                // The pill is capped at a share of the row and
                                // ellipsises beyond it, so it can never push the
                                // banner wider than the screen — narrow
                                // handsets and large font scales included.
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: constraints.maxWidth * 0.6,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.s6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      'Only '
                                      '${formatQuantityValue(product.stockKg)} '
                                      'KG left!',
                                      style: AppText.badge.copyWith(
                                        color: Colors.white,
                                        fontSize: 11,
                                      ),
                                      maxLines: 1,
                                      softWrap: false,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  if (hidden > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xxs),
                      child: Text(
                        '+ $hidden more product'
                        '${hidden == 1 ? '' : 's'} below threshold',
                        style: AppText.captionSmall.copyWith(
                          color: AppColors.alertTint,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
