import 'package:flutter/material.dart';

import '../../../components/feed_thumbnail.dart';
import '../../../components/stock_badge.dart';
import '../../../models/product.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../product_details/product_details_screen.dart';

/// A single product row on the Inventory screen.
///
/// Carries the wireframe's critical-stock treatment: a red banner across the top
/// corner, a red card outline, and a red "available" pill. The action bar offers
/// a restock button and a one-tap "sell" button that drops the default 25 KG
/// straight into the POS cart.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onRestock,
    required this.onSell,
  });

  final Product product;

  /// Opens the stock-entry dialog for this product.
  final VoidCallback onRestock;

  /// Adds [quickSellKg] of this product to the POS cart.
  final VoidCallback onSell;

  /// Quantity the quick-sell button adds, matching the wireframe's 25 KG.
  static const double quickSellKg = 25;

  @override
  Widget build(BuildContext context) {
    final bool isCritical = product.isCritical;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(
          color: isCritical ? AppColors.alert : AppColors.border,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (isCritical)
            Container(
              color: AppColors.alert,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s10,
                vertical: AppSpacing.xxs,
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.error_outline,
                    size: 13,
                    color: Colors.white,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      'CRITICAL STOCK - AT OR BELOW '
                      '${product.minThresholdKg.toInt()} KG',
                      style: AppText.codeChip.copyWith(color: Colors.white),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s14),
            child: Column(
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext context) =>
                                ProductDetailsScreen(product: product),
                          ),
                        );
                      },
                      child: FeedThumbnail(
                        product: product,
                        size: 80,
                        borderRadius: AppRadius.md,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            product.name,
                            style: AppText.itemTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Bags of ${product.bagSizeKg} KG - '
                            '${product.category.label}',
                            style: AppText.captionSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const Divider(height: 1),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'PRICE PER KG',
                                      style: AppText.metricLabel.copyWith(
                                        fontSize: 10,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '${product.pricePerKgXaf} XAF',
                                        style: AppText.money,
                                        maxLines: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              // The availability column is the flexible one:
                              // it gives way first on a narrow handset so the
                              // price always stays readable.
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: <Widget>[
                                    Text(
                                      'AVAILABLE',
                                      style: AppText.metricLabel.copyWith(
                                        fontSize: 10,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    StockBadge(
                                      stockKg: product.stockKg,
                                      isCritical: isCritical,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _CardButton(
                        label: 'Restock',
                        icon: Icons.add,
                        background: AppColors.chipBackground,
                        foreground: AppColors.textStrong,
                        iconColor: AppColors.primary,
                        onTap: onRestock,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _CardButton(
                        label: '+ Sell '
                            '(${quickSellKg.toInt()} KG)',
                        icon: Icons.shopping_bag_outlined,
                        background: AppColors.primary,
                        foreground: Colors.white,
                        iconColor: AppColors.accentBright,
                        onTap: onSell,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact pill button used in the product card's action bar.
class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.iconColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.controlBorder,
        child: Ink(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.s6,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: AppRadius.controlBorder,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 14, color: iconColor),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  label,
                  style: AppText.button.copyWith(color: foreground),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
