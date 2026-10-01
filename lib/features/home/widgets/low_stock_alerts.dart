import 'package:flutter/material.dart';

import '../../../models/product.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';

/// Red banner listing every product below the minimum stock threshold.
class LowStockAlerts extends StatelessWidget {
  const LowStockAlerts({
    super.key,
    required this.products,
    this.maxVisible = 3,
  });

  final List<Product> products;

  /// How many items to list before collapsing the remainder into a counter.
  final int maxVisible;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const _AllHealthyCard();
    }

    final List<Product> visible = products.take(maxVisible).toList();
    final int hidden = products.length - visible.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.alertTint,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.alert.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.warning_amber_rounded,
                size: 20,
                color: AppColors.alert,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Low Stock Alert',
                style: AppText.sectionTitle.copyWith(color: AppColors.alert),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.alert,
                  borderRadius: AppRadius.chipBorder,
                ),
                child: Text(
                  '${products.length}',
                  style: AppText.label.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final Product product in visible) _AlertRow(product: product),
          if (hidden > 0)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                '+ $hidden more item${hidden == 1 ? '' : 's'} below threshold',
                style: AppText.caption.copyWith(
                  color: AppColors.alert,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.alert,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '${product.name} — Only ${formatKg(product.stockKg)} left!',
              style: AppText.bodyStrong.copyWith(color: AppColors.alert),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown when every product is above the minimum threshold.
class _AllHealthyCard extends StatelessWidget {
  const _AllHealthyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.successTint,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.check_circle_outline, color: AppColors.success, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Text(
            'All stock levels are healthy',
            style: AppText.bodyStrong.copyWith(color: AppColors.success),
          ),
        ],
      ),
    );
  }
}
