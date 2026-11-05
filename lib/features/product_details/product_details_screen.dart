import 'package:flutter/material.dart';

import '../../components/feed_thumbnail.dart';
import '../../components/stock_badge.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/currency.dart';
import '../pos/pos_screen.dart';

/// Dedicated Product Details screen following the UX flow and layout
/// philosophy of the reference app.
///
/// Features:
/// - Prominent top hero image with floating back button and overlapping circular badge.
/// - Full product title, reference code, category tags and stock status.
/// - In-depth agricultural feed description, nutritional composition and feeding instructions.
/// - Quick-add kilogram quantity controls directly to the local cash cart.
/// - "Related Products" section with thumbnail, description snippet, price, thumbs-up icon,
///   and one-tap "Add" button.
/// - Floating cart pill button at bottom-right displaying current item count.
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _selectedAddKg = 25;

  List<Product> _getRelatedProducts(AppState state) {
    // Show products in the same category first, followed by others, excluding current
    final List<Product> sameCategory = state.products
        .where((Product p) =>
            p.id != widget.product.id && p.category == widget.product.category)
        .toList();
    final List<Product> otherCategory = state.products
        .where((Product p) =>
            p.id != widget.product.id && p.category != widget.product.category)
        .toList();

    return <Product>[...sameCategory, ...otherCategory];
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final Product product = widget.product;
    final List<Product> related = _getRelatedProducts(state);
    final int cartCount = state.cartItemCount;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.only(bottom: 96),
            children: <Widget>[
              // Hero Image with Overlapping Badge
              _ProductHero(product: product),

              // Product Info & Header
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      product.name,
                      style: AppText.screenTitle.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Ref: ${product.code} • Sacks of ${product.bagSizeKg} KG • Provenderie La Grâce',
                      style: AppText.caption.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: <Widget>[
                        Text(
                          'Stock Status: ',
                          style: AppText.caption.copyWith(fontWeight: FontWeight.w600),
                        ),
                        StockBadge(
                          stockKg: product.stockKg,
                          isCritical: product.isCritical,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: product.accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(
                              color: product.accent.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            product.category.label,
                            style: AppText.codeChip.copyWith(
                              color: product.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Price & Quick Quantity Selection Box
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.cardBorder,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: <Widget>[
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'PRICE PER KG',
                                    style: AppText.metricLabel.copyWith(fontSize: 10),
                                  ),
                                  Text(
                                    '${formatXaf(product.pricePerKgXaf)} / KG',
                                    style: AppText.money.copyWith(
                                      color: AppColors.primary,
                                      fontSize: 20,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <int>[10, 25, 50, 100].map((int kg) {
                                  final bool isSelected = _selectedAddKg == kg;
                                  return Padding(
                                    padding: const EdgeInsets.only(left: 4),
                                    child: InkWell(
                                      onTap: () => setState(() => _selectedAddKg = kg),
                                      borderRadius: BorderRadius.circular(6),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppColors.primary
                                              : AppColors.chipBackground,
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(
                                            color: isSelected
                                                ? AppColors.primary
                                                : AppColors.border,
                                          ),
                                        ),
                                        child: Text(
                                          '${kg}kg',
                                          style: AppText.codeChip.copyWith(
                                            color: isSelected
                                                ? Colors.white
                                                : AppColors.textStrong,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(
                                Icons.add_shopping_cart,
                                size: 18,
                                color: Colors.white,
                              ),
                              label: Text(
                                'Add $_selectedAddKg KG to Sale (${formatXaf(product.pricePerKgXaf * _selectedAddKg)})',
                                style: AppText.button.copyWith(color: Colors.white),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.sm,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: AppRadius.controlBorder,
                                ),
                              ),
                              onPressed: () {
                                state.addToCart(
                                  product,
                                  _selectedAddKg.toDouble(),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Description Section
                    Text(
                      'Product Description',
                      style: AppText.sectionTitle.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      product.fullDescription,
                      style: AppText.body.copyWith(
                        color: AppColors.textStrong,
                        height: 1.45,
                      ),
                    ),

                    if (product.composition != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.cardBorder,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.science_outlined,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    'Nutritional Composition',
                                    style: AppText.bodyStrong.copyWith(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              product.composition!,
                              style: AppText.caption.copyWith(
                                color: AppColors.textStrong,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    if (product.instructions != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.cardBorder,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.menu_book_outlined,
                                  size: 16,
                                  color: AppColors.accent,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    'Feeding Instructions & Dosage',
                                    style: AppText.bodyStrong.copyWith(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              product.instructions!,
                              style: AppText.caption.copyWith(
                                color: AppColors.textStrong,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: AppSpacing.xl),

                    // Related Products Section (Matching "Menu" in reference screenshot)
                    Text(
                      'Related Products',
                      style: AppText.sectionTitle.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final Product item in related)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _RelatedProductCard(
                          product: item,
                          onTap: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (BuildContext context) =>
                                    ProductDetailsScreen(product: item),
                              ),
                            );
                          },
                          onAdd: () {
                            state.addToCart(item, 25);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          // Floating Cart Pill Button (Matching bottom right of reference screenshot)
          Positioned(
            right: AppSpacing.lg,
            bottom: AppSpacing.lg,
            child: Material(
              color: Colors.transparent,
              elevation: 4,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PosScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(
                        Icons.shopping_cart_outlined,
                        size: 20,
                        color: Colors.white,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '$cartCount ${cartCount == 1 ? 'Item' : 'Items'} in cart',
                        style: AppText.button.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hero banner with overlapping badge and safe back button.
class _ProductHero extends StatelessWidget {
  const _ProductHero({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        // Hero Image
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(24),
          ),
          child: SizedBox(
            height: 240,
            width: double.infinity,
            child: FeedThumbnail(
              product: product,
              size: double.infinity,
              borderRadius: 0,
              showCode: false,
            ),
          ),
        ),

        // Back button in SafeArea
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  child: IconButton(
                    icon: const Icon(
                      Icons.share_outlined,
                      size: 20,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ),

        // Overlapping Brand Badge at bottom-left
        Positioned(
          left: AppSpacing.lg,
          bottom: -22,
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border, width: 2),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.storefront_outlined,
                size: 26,
                color: product.accent,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Related Product row matching the item layout in the reference screenshot.
class _RelatedProductCard extends StatelessWidget {
  const _RelatedProductCard({
    required this.product,
    required this.onTap,
    required this.onAdd,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.cardBorder,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Left Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        product.name,
                        style: AppText.itemTitle.copyWith(fontSize: 15),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        product.fullDescription,
                        style: AppText.caption.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: <Widget>[
                          Text(
                            '${product.pricePerKgXaf} XAF',
                            style: AppText.money.copyWith(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          const Icon(
                            Icons.thumb_up,
                            size: 13,
                            color: Color(0xFF16A34A),
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: onAdd,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.chipBackground,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.pill),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                'Add',
                                style: AppText.caption.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),

                // Right Thumbnail
                FeedThumbnail(
                  product: product,
                  size: 76,
                  borderRadius: AppRadius.md,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
