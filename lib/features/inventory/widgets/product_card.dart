import 'package:flutter/material.dart';

import '../../../components/product_thumbnail.dart';
import '../../../components/status_badge.dart';
import '../../../models/product.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';

/// One product row in the inventory list.
///
/// Sufficient stock is shown with a green badge; critical stock (below the
/// minimum threshold) paints the whole card red.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onTap});

  final Product product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool isCritical = product.isLowStock;

    return Material(
      color: isCritical ? AppColors.alertTint : AppColors.surface,
      borderRadius: AppRadius.cardBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardBorder,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md + 2),
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            border: Border.all(
              color: isCritical
                  ? AppColors.alert.withValues(alpha: 0.5)
                  : AppColors.border,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              ProductThumbnail(product: product, size: 56),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyStrong,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${formatXaf(product.pricePerKgXaf)} / KG',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: StatusBadge(
                        compact: true,
                        icon: isCritical
                            ? Icons.warning_amber_rounded
                            : Icons.check_circle_outline,
                        label: isCritical
                            ? '${formatKg(product.stockKg)} left'
                            : '${formatKg(product.stockKg)} available',
                        foreground:
                            isCritical ? AppColors.alert : AppColors.success,
                        background: isCritical
                            ? AppColors.surface
                            : AppColors.successTint,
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
  }
}
