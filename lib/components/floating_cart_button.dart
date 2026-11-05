import 'package:flutter/material.dart';

import '../features/pos/pos_screen.dart';
import '../state/app_state.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import 'count_badge.dart';

/// Floating Action Button (`FAB`) for the Cart & Checkout page.
///
/// Replaces the bottom navigation bar cart icon per client requirement.
/// Displays the live cart item count badge and opens the dedicated
/// [PosScreen] when tapped.
class FloatingCartButton extends StatelessWidget {
  const FloatingCartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final int count = state.cartItemCount;

    return FloatingActionButton(
      heroTag: 'app_floating_cart_button',
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      tooltip: 'Ouvrir le panier',
      elevation: 4,
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext context) => const PosScreen(),
          ),
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          const Icon(
            Icons.shopping_cart,
            size: 24,
            color: Colors.white,
          ),
          if (count > 0)
            Positioned(
              top: -6,
              right: -8,
              child: CountBadge(count: count),
            ),
        ],
      ),
    );
  }
}
