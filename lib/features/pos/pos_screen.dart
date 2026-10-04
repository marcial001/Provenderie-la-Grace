import 'package:flutter/material.dart';

import '../../components/section_heading.dart';
import '../../models/payment_method.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_spacing.dart';
import '../inventory/widgets/category_filter_chips.dart';
import 'widgets/cart_panel.dart';
import 'widgets/pos_product_row.dart';
import 'widgets/quick_add_selector.dart';

/// POS — point of sale.
///
/// The wireframe's `POSScreen` as a single scrolling column: the quick-add
/// quantity picker, the category filters, the product list and the checkout
/// panel. [quickAddKg] and the payment method are the only local state; the cart
/// itself lives in [AppState] so the stock deduction and audit trail happen
/// exactly once, wherever the sale is confirmed.
class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  /// Quantity selected by default in the quick-add row.
  static const int defaultQuickAddKg = 25;

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  int _quickAddKg = PosScreen.defaultQuickAddKg;
  ProductCategory? _category;
  PaymentMethod _paymentMethod = PaymentMethod.cash;

  bool _matches(Product product) =>
      _category == null || product.category == _category;

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final List<Product> visible =
        state.products.where(_matches).toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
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
          paymentMethod: _paymentMethod,
          onQuantityDelta: state.updateCartQuantity,
          onPriceChanged: state.setCartPrice,
          onRemoveLine: state.removeCartLine,
          onClear: state.clearCart,
          onPaymentMethodChanged: (PaymentMethod method) =>
              setState(() => _paymentMethod = method),
          onConfirm: () => state.confirmSale(_paymentMethod),
        ),
      ],
    );
  }
}
