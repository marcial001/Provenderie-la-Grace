import 'package:flutter/material.dart';

import '../../../components/feed_thumbnail.dart';
import '../../../components/section_heading.dart';
import '../../../components/stock_badge.dart';
import '../../../models/product.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../product_details/product_details_screen.dart';

/// The "Stock Preview" card listing a handful of references.
///
/// Shows the first [visibleCount] products with their thumbnail, unit price and
/// a stock pill that turns red at the minimum threshold, plus a link through to
/// the full Inventory screen.
class StockPreviewCard extends StatelessWidget {
  const StockPreviewCard({
    super.key,
    required this.products,
    required this.totalCount,
    required this.onSeeAll,
  });

  /// Products to preview, already trimmed by the caller.
  final List<Product> products;

  /// Total number of references held, shown in the "See all" link.
  final int totalCount;

  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionHeading(
            title: 'Stock preview',
            padding: EdgeInsets.zero,
            trailing: GestureDetector(
              onTap: onSeeAll,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'See all ($totalCount)',
                    style: AppText.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward,
                    size: 13,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (int index = 0; index < products.length; index++)
            Padding(
              padding: EdgeInsets.only(
                top: index == 0 ? 0 : AppSpacing.sm,
                bottom: index == products.length - 1 ? 0 : AppSpacing.sm,
              ),
              child: _PreviewRow(
                product: products[index],
                showDivider: index != products.length - 1,
              ),
            ),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.product, required this.showDivider});

  final Product product;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext context) =>
                    ProductDetailsScreen(product: product),
              ),
            );
          },
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
            child: Row(
              children: <Widget>[
                FeedThumbnail(
                  product: product,
                  size: 36,
                  borderRadius: AppRadius.md,
                  showCode: false,
                ),
                const SizedBox(width: AppSpacing.s10),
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
                      Text(
                        '${product.pricePerKgXaf} FCFA / KG',
                        style: AppText.metaMono,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                StockBadge(
                  stockKg: product.stockKg,
                  isCritical: product.isCritical,
                  showIcon: false,
                  compact: true,
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          const Padding(
            padding: EdgeInsets.only(top: AppSpacing.sm),
            child: Divider(height: 1),
          ),
      ],
    );
  }
}
