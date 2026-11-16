import 'package:flutter/material.dart';

import '../../components/toast_banner.dart';
import '../../models/sale_record.dart';
import '../../navigation/app_section.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/currency.dart';
import 'widgets/cart_panel.dart';
import 'widgets/sale_success_dialog.dart';

/// POS / Cart & Checkout Screen.
///
/// Dedicated full-screen cart and cash checkout view opened exclusively
/// via the Floating Cart Button (FAB). Holds current sale lines, quantity steppers,
/// custom price override, cash collection notice, and sale confirmation.
class PosScreen extends StatelessWidget {
  const PosScreen({super.key});

  void _showSaleSuccessFeedback(
    BuildContext context,
    SaleRecord sale,
    AppState state,
    bool canPop,
  ) {
    // 1. Instant floating SnackBar
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF047857),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(AppSpacing.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        content: Row(
          children: <Widget>[
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                'Vente de ${formatXaf(sale.totalAmountXaf)} validée (${sale.receiptNumber})',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 4),
      ),
    );

    // 2. High-salience modal with thermal receipt details & new sale action
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext ctx) => SaleSuccessDialog(
        sale: sale,
        onNewSale: () {
          if (canPop) {
            Navigator.of(context).pop();
          }
          state.selectSection(AppSection.inventory);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final bool canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: canPop
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                tooltip: 'Retour',
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        title: Text(
          'Panier & Caisse',
          style: AppText.screenTitle.copyWith(color: Colors.white),
        ),
        actions: <Widget>[
          if (state.cart.isNotEmpty)
            TextButton.icon(
              onPressed: state.clearCart,
              icon: const Icon(Icons.delete_outline, size: 18, color: Colors.white70),
              label: const Text(
                'Vider',
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: Stack(
        children: <Widget>[
          ListView(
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
                onConfirm: () {
                  final SaleRecord? sale = state.confirmSale();
                  if (sale != null) {
                    _showSaleSuccessFeedback(context, sale, state, canPop);
                  }
                },
                onConfirmWithCash: (int cashGiven, int changeDue) {
                  final SaleRecord? sale = state.confirmSale(
                    cashGivenXaf: cashGiven,
                    changeDueXaf: changeDue,
                  );
                  if (sale != null) {
                    _showSaleSuccessFeedback(context, sale, state, canPop);
                  }
                },
              ),
              if (state.cart.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Ajouter d\'autres produits du catalogue'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.controlBorder,
                    ),
                  ),
                  onPressed: () {
                    if (canPop) {
                      Navigator.of(context).pop();
                    }
                    state.selectSection(AppSection.inventory);
                  },
                ),
              ],
            ],
          ),
          if (state.toast != null)
            Positioned(
              top: AppSpacing.sm,
              left: AppSpacing.md,
              right: AppSpacing.md,
              child: ToastBanner(
                message: state.toast!,
                onClose: state.dismissToast,
              ),
            ),
        ],
      ),
    );
  }
}
