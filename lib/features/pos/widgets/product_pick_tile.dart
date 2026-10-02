import 'package:flutter/material.dart';

import '../../../components/product_thumbnail.dart';
import '../../../models/product.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';
import 'quantity_stepper.dart';

/// A selectable product tile in the POS grid, with inline +/- controls.
class ProductPickTile extends StatelessWidget {
  const ProductPickTile({
    super.key,
    required this.product,
    required this.quantityKg,
    required this.onDecrement,
    required this.onIncrement,
  });

  final Product product;
  final int quantityKg;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final bool inCart = quantityKg > 0;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(
          color: inCart ? AppColors.primary : AppColors.border,
          width: inCart ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              ProductThumbnail(product: product, size: 38),
              const Spacer(),
              if (inCart)
                const Icon(
                  Icons.check_circle,
                  size: 18,
                  color: AppColors.primary,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.bodyStrong.copyWith(fontSize: 13.5, height: 1.25),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${formatXaf(product.pricePerKgXaf)} / KG',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          QuantityStepper(
            quantityKg: quantityKg,
            onDecrement: onDecrement,
            onIncrement: onIncrement,
          ),
        ],
      ),
    );
  }
}
