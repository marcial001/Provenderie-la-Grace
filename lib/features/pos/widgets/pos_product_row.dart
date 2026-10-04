import 'package:flutter/material.dart';

import '../../../components/feed_thumbnail.dart';
import '../../../models/product.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';

/// One selectable product inside the POS list.
///
/// Shows the photo, name, unit price and remaining stock (red when critical),
/// plus the button that adds the currently selected quick-add quantity.
class PosProductRow extends StatelessWidget {
  const PosProductRow({
    super.key,
    required this.product,
    required this.quickAddKg,
    required this.onAdd,
  });

  final Product product;

  /// Kilograms this row adds when tapped.
  final int quickAddKg;

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final bool isCritical = product.isCritical;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.controlBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          FeedThumbnail(
            product: product,
            size: 40,
            borderRadius: AppRadius.sm,
            showCode: false,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  product.name,
                  style: AppText.itemTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      TextSpan(text: '${product.pricePerKgXaf} XAF / KG  -  '),
                      TextSpan(
                        text:
                            '${formatQuantityValue(product.stockKg)} KG rest.',
                        style: TextStyle(
                          color: isCritical
                              ? AppColors.alert
                              : AppColors.successText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  style: AppText.metaMono,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onAdd,
              borderRadius: AppRadius.controlBorder,
              child: Ink(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.s6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: AppRadius.controlBorder,
                  border: Border.all(color: AppColors.primaryDark),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.add,
                      size: 14,
                      color: AppColors.accentBright,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${quickAddKg}kg',
                      style: AppText.badge.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
