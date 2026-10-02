import 'package:flutter/material.dart';

import '../../../components/product_thumbnail.dart';
import '../../../models/cart_line.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';
import 'quantity_stepper.dart';

/// One line of the shopping cart: name, quantity, editable price and total.
class CartLineTile extends StatelessWidget {
  const CartLineTile({
    super.key,
    required this.line,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
    required this.onEditPrice,
  });

  final CartLine line;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;
  final VoidCallback onEditPrice;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              ProductThumbnail(product: line.product, size: 34),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  line.product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyStrong,
                ),
              ),
              GestureDetector(
                onTap: onRemove,
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(Icons.close, size: 18, color: AppColors.textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              SizedBox(
                width: 128,
                child: QuantityStepper(
                  quantityKg: line.quantityKg,
                  onDecrement: onDecrement,
                  onIncrement: onIncrement,
                ),
              ),
              const Spacer(),
              _PriceChip(
                unitPriceXaf: line.unitPriceXaf,
                overridden: line.hasCustomPrice,
                onTap: onEditPrice,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Text('Line total', style: AppText.caption),
              const Spacer(),
              Text(
                formatXaf(line.totalXaf),
                style: AppText.bodyStrong.copyWith(color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Price pill that opens the override sheet; highlighted when modified.
class _PriceChip extends StatelessWidget {
  const _PriceChip({
    required this.unitPriceXaf,
    required this.overridden,
    required this.onTap,
  });

  final int unitPriceXaf;
  final bool overridden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = overridden ? AppColors.accent : AppColors.primary;
    final Color background =
        overridden ? AppColors.accentTint : AppColors.primaryTint;

    return Material(
      color: background,
      borderRadius: AppRadius.chipBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.chipBorder,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 6,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '${formatXaf(unitPriceXaf)} / KG',
                style: AppText.label.copyWith(
                  fontSize: 11.5,
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 5),
              Icon(Icons.edit_outlined, size: 13, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}
