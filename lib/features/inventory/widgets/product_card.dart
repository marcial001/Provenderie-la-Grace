import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../components/feed_thumbnail.dart';
import '../../../components/stock_badge.dart';
import '../../../models/product.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';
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
    HapticFeedback.selectionClick();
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
                      'STOCK CRITIQUE - SEUIL : '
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

                          // Price per KG, Bag price (50 KG) & Available Stock Row
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'PRIX / KG',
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
                                          fontSize: 14,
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
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'SAC (50 KG)',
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
                                        formatXaf(product.pricePerKgXaf * 50),
                                        style: AppText.money.copyWith(
                                          fontSize: 14,
                                          color: const Color(0xFFB45309),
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
                                    'DISPONIBLE',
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
                const SizedBox(height: AppSpacing.sm),

                // Quick Bag Selection Bar (50 KG presets)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          _updateQuantity(50);
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _quantity == 50
                                ? AppColors.primary.withValues(alpha: 0.12)
                                : AppColors.chipBackground,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _quantity == 50
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.inventory_2_outlined,
                                size: 12,
                                color: _quantity == 50
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '1 Sac (50kg)',
                                style: AppText.captionSmall.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: _quantity == 50
                                      ? AppColors.primary
                                      : AppColors.textStrong,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          _updateQuantity(100);
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _quantity == 100
                                ? AppColors.primary.withValues(alpha: 0.12)
                                : AppColors.chipBackground,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: _quantity == 100
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: Text(
                            '2 Sacs (100kg)',
                            style: AppText.captionSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: _quantity == 100
                                  ? AppColors.primary
                                  : AppColors.textStrong,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          widget.onAddToCart(50);
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFF59E0B)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.add_shopping_cart,
                                size: 12,
                                color: Color(0xFFB45309),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '+1 Sac direct',
                                style: AppText.captionSmall.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFFB45309),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Updated Card Controls: Quantity Selector + Single "Ajouter" Button
                Row(
                  children: <Widget>[
                    // Quantity Input / Stepper Field
                    Container(
                      height: 44,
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
                              minWidth: 40,
                              minHeight: 44,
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
                              minWidth: 40,
                              minHeight: 44,
                            ),
                            tooltip: 'Augmenter',
                            onPressed: () =>
                                _updateQuantity(_quantity + 5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),

                    // Single "Ajouter" Button
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton.icon(
                          icon: const Icon(
                            Icons.add_shopping_cart,
                            size: 18,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Ajouter',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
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
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            widget.onAddToCart(_quantity);
                          },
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
