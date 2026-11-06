import 'package:flutter/material.dart';

import '../../../components/feed_thumbnail.dart';
import '../../../components/stock_badge.dart';
import '../../../models/product.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../product_details/product_details_screen.dart';

/// A single product row on the Products / Catalog screen.
///
/// Features an enlarged product image, larger product title, and a direct
/// quantity input/selector alongside a single "Add" button to drop the
/// specified kilograms directly into the POS cart.
class ProductCard extends StatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  final Product product;

  /// Callback to add the chosen quantity to the cart.
  final void Function(double quantityKg) onAddToCart;

  /// Default starting quantity for quick add.
  static const double defaultQuantityKg = 25;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  double _quantity = ProductCard.defaultQuantityKg;
  late final TextEditingController _qtyController = TextEditingController(
    text: _quantity.toInt().toString(),
  );

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  void _updateQuantity(double newQty) {
    if (newQty <= 0) return;
    setState(() {
      _quantity = newQty;
      _qtyController.text = _quantity == _quantity.roundToDouble()
          ? _quantity.toInt().toString()
          : _quantity.toStringAsFixed(1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final Product product = widget.product;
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
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    // Enlarged Product Image (Utilizing freed-up space)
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
                        size: 90,
                        borderRadius: AppRadius.md,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),

                    // Expanded Product Details with Enlarged Title
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          // Enlarged product title without subtitle text
                          Text(
                            product.name,
                            style: AppText.screenTitle.copyWith(
                              fontSize: 18,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppSpacing.sm),

                          // Price per KG & Available Stock Row
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'PRICE / KG',
                                      style: AppText.metricLabel.copyWith(
                                        fontSize: 10,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 1),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '${product.pricePerKgXaf} FCFA',
                                        style: AppText.money.copyWith(
                                          fontSize: 15,
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                        maxLines: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Column(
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
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Updated Card Controls: Quantity Selector + Single "Add" Button
                Row(
                  children: <Widget>[
                    // Quantity Input / Stepper Field
                    Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.chipBackground,
                        borderRadius: AppRadius.controlBorder,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          IconButton(
                            icon: const Icon(Icons.remove, size: 16),
                            color: AppColors.textPrimary,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 38,
                            ),
                            tooltip: 'Diminuer',
                            onPressed: _quantity > 5
                                ? () => _updateQuantity(_quantity - 5)
                                : null,
                          ),
                          SizedBox(
                            width: 38,
                            child: TextField(
                              controller: _qtyController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              textAlign: TextAlign.center,
                              style: AppText.figure.copyWith(
                                fontSize: 13,
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                              decoration: const InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                border: InputBorder.none,
                              ),
                              onSubmitted: (String val) {
                                final double? parsed =
                                    double.tryParse(val.replaceAll(',', '.'));
                                if (parsed != null && parsed > 0) {
                                  _updateQuantity(parsed);
                                } else {
                                  _qtyController.text =
                                      _quantity.toInt().toString();
                                }
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.xxs),
                            child: Text(
                              'KG',
                              style: AppText.captionSmall.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add, size: 16),
                            color: AppColors.primary,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 38,
                            ),
                            tooltip: 'Augmenter',
                            onPressed: () =>
                                _updateQuantity(_quantity + 5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),

                    // Single "Add" Button
                    Expanded(
                      child: SizedBox(
                        height: 38,
                        child: ElevatedButton.icon(
                          icon: const Icon(
                            Icons.add_shopping_cart,
                            size: 16,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Add',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppRadius.controlBorder,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                            ),
                          ),
                          onPressed: () => widget.onAddToCart(_quantity),
                        ),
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
