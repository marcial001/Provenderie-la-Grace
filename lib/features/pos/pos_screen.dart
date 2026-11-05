import 'package:flutter/material.dart';

import '../../navigation/app_section.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'widgets/cart_panel.dart';

/// POS — Point of Sale & Cash Checkout.
///
/// Clean cart and cash settlement screen: holds the current sale cart lines,
/// running totals, physical cash collection confirmation, and checkout action.
/// The catalog products were cleanly removed so this page is dedicated to
/// reviewing and confirming the sale.
class PosScreen extends StatelessWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: <Widget>[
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
        if (state.cart.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add More Products from Inventory'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.controlBorder,
              ),
            ),
            onPressed: () => state.selectSection(AppSection.inventory),
          ),
        ],
      ],
    );
  }
}
