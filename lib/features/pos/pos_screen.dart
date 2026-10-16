import 'package:flutter/material.dart';

import '../../components/section_heading.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_spacing.dart';
import '../inventory/widgets/category_filter_chips.dart';
import 'widgets/cart_basket_button.dart';
import 'widgets/cart_panel.dart';
import 'widgets/pos_product_row.dart';
import 'widgets/quick_add_selector.dart';

/// POS — point of sale.
///
/// The wireframe's `POSScreen` as a single scrolling column: the quick-add
/// quantity picker, the category filters, the product list and the checkout
/// panel. The selected weight and the category filter are the only local state;
/// the cart itself lives in [AppState], so the stock deduction and the audit
/// entry happen exactly once, wherever the sale is confirmed.
///
/// Settlement is cash only — this is a local counter business — so there is no
/// payment method to choose before confirming.
class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  /// Quantity selected by default in the quick-add row.
  static const int defaultQuickAddKg = 25;

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  /// How long the floating basket takes to travel down to the checkout panel.
  static const Duration _revealDuration = Duration(milliseconds: 320);

  final ScrollController _scrollController = ScrollController();

  int _quickAddKg = PosScreen.defaultQuickAddKg;
  ProductCategory? _category;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool _matches(Product product) =>
      _category == null || product.category == _category;

  /// Brings the checkout panel into view.
  ///
  /// The panel sits below the whole product list, so the floating basket has to
  /// travel to the end of the screen rather than simply appear.
  Future<void> _revealCart() async {
    if (!_scrollController.hasClients) {
      return;
    }
    await _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: _revealDuration,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final List<Product> visible =
        state.products.where(_matches).toList(growable: false);
    final int itemCount = state.cartItemCount;

    return Stack(
      children: <Widget>[
        ListView(
          controller: _scrollController,
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            // Keep the confirm button clear of the floating basket.
            itemCount > 0
                ? AppSpacing.xxl + CartBasketButton.clearance
                : AppSpacing.xxl,
          ),
          children: <Widget>[
            QuickAddSelector(
              selectedKg: _quickAddKg,
              onSelected: (int kg) => setState(() => _quickAddKg = kg),
            ),
            const SizedBox(height: AppSpacing.md),
            CategoryFilterChips(
              selected: _category,
              onSelected: (ProductCategory? value) =>
                  setState(() => _category = value),
            ),
            const SizedBox(height: AppSpacing.md),
            const SectionHeading(title: 'Products', padding: EdgeInsets.zero),
            const SizedBox(height: AppSpacing.sm),
            for (final Product product in visible)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: PosProductRow(
                  product: product,
                  quickAddKg: _quickAddKg,
                  onAdd: () => state.addToCart(
                    product,
                    _quickAddKg.toDouble(),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            CartPanel(
              lines: state.cart,
              totalKg: state.cartTotalKg,
              totalXaf: state.cartTotalXaf,
              onQuantityDelta: state.updateCartQuantity,
              onPriceChanged: state.setCartPrice,
              onRemoveLine: state.removeCartLine,
              onClear: state.clearCart,
              onConfirm: state.confirmSale,
            ),
          ],
        ),
        if (itemCount > 0)
          Positioned(
            right: AppSpacing.lg,
            bottom: AppSpacing.lg,
            child: CartBasketButton(
              itemCount: itemCount,
              onPressed: _revealCart,
            ),
          ),
      ],
    );
  }
}
