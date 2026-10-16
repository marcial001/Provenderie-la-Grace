import 'package:flutter/material.dart';

import '../../../components/count_badge.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

/// The floating basket on the POS screen.
///
/// Appears as soon as the current sale holds a line, carries the live line
/// count, and takes the operator down to the checkout panel. It exists because
/// that panel sits below a list of up to eight products: without it, someone who
/// has just tapped "+ 25kg" on a product near the top has no immediate sign that
/// the line landed.
class CartBasketButton extends StatelessWidget {
  const CartBasketButton({
    super.key,
    required this.itemCount,
    required this.onPressed,
    this.tooltip = 'Review the current sale',
  });

  /// Space a scrolling screen must leave free below its last control so this
  /// button never rests on top of it: the button itself plus a comfortable gap.
  static const double clearance = 56 + AppSpacing.lg;

  /// Number of lines in the current sale, shown on the badge.
  final int itemCount;

  final VoidCallback onPressed;

  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        FloatingActionButton(
          onPressed: onPressed,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 3,
          tooltip: tooltip,
          child: const Icon(Icons.shopping_basket_outlined, size: 24),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: CountBadge(
            count: itemCount,
            height: 20,
            textStyle: AppText.badge,
          ),
        ),
      ],
    );
  }
}
