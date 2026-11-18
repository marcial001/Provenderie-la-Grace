import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _selectedAddKg = 25;

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final Product product = widget.product;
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
                      'Réf : ${product.code} • Sacs de ${product.bagSizeKg} KG • Provenderie La Grâce',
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
                          'État du stock : ',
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
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'PRIX AU KG',
                                      style: AppText.metricLabel.copyWith(fontSize: 10),
                                    ),
                                    Text(
                                      '${formatXaf(product.pricePerKgXaf)} / KG',
                                      style: AppText.money.copyWith(
                                        color: AppColors.primary,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'PRIX DU SAC (50 KG)',
                                      style: AppText.metricLabel.copyWith(fontSize: 10),
                                    ),
                                    Text(
                                      formatXaf(product.pricePerKgXaf * 50),
                                      style: AppText.money.copyWith(
                                        color: const Color(0xFFB45309),
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const Divider(height: 1),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'CHOIX RAPIDE DE QUANTITÉ :',
                            style: AppText.metricLabel.copyWith(fontSize: 10),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: <Map<String, dynamic>>[
                              <String, dynamic>{'label': '10 kg', 'kg': 10},
                              <String, dynamic>{'label': '25 kg', 'kg': 25},
                              <String, dynamic>{'label': '1 Sac (50 kg)', 'kg': 50},
                              <String, dynamic>{'label': '2 Sacs (100 kg)', 'kg': 100},
                              <String, dynamic>{'label': '5 Sacs (250 kg)', 'kg': 250},
                            ].map((Map<String, dynamic> item) {
                              final int kg = item['kg'] as int;
                              final String label = item['label'] as String;
                              final bool isSelected = _selectedAddKg == kg;
                              return InkWell(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _selectedAddKg = kg);
                                },
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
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
                                    label,
                                    style: AppText.captionSmall.copyWith(
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textStrong,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(
                                Icons.add_shopping_cart,
                                size: 18,
                                color: Colors.white,
                              ),
                              label: Text(
                                _selectedAddKg % 50 == 0
                                    ? 'Ajouter ${_selectedAddKg ~/ 50} Sac${_selectedAddKg ~/ 50 > 1 ? 's' : ''} ($_selectedAddKg KG) - ${formatXaf(product.pricePerKgXaf * _selectedAddKg)}'
                                    : 'Ajouter $_selectedAddKg KG (${formatXaf(product.pricePerKgXaf * _selectedAddKg)})',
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
                                HapticFeedback.lightImpact();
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
                      'Description du produit',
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
                                    'Composition nutritionnelle',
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
                                    'Mode d\'emploi & Posologie',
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

                    const SizedBox(height: AppSpacing.xxl),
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
                  HapticFeedback.lightImpact();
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
                        '$cartCount article${cartCount <= 1 ? '' : 's'} au panier',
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
