import 'package:flutter/material.dart';

import '../../navigation/app_section.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import 'widgets/cart_panel.dart';

/// POS / Cart & Checkout Screen.
///
/// Dedicated full-screen cart and cash checkout view opened exclusively
/// via the Floating Cart Button (FAB). Holds current sale lines, quantity steppers,
/// custom price override, cash collection notice, and sale confirmation.
class PosScreen extends StatelessWidget {
  const PosScreen({super.key});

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
      body: ListView(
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
              state.confirmSale();
            },
            onConfirmWithCash: (int cashGiven, int changeDue) {
              state.confirmSale(
                cashGivenXaf: cashGiven,
                changeDueXaf: changeDue,
              );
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
    );
  }
}
