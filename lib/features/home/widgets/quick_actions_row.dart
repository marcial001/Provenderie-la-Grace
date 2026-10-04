import 'package:flutter/material.dart';

import '../../../components/action_tile_button.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';

/// The three "Quick Actions" buttons under the dashboard metrics.
///
/// One filled primary action (New Sale) and two outlined ones (Add Stock,
/// Generate Report), matching the wireframe's three-column row.
class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({
    super.key,
    required this.onNewSale,
    required this.onAddStock,
    required this.onGenerateReport,
  });

  final VoidCallback onNewSale;
  final VoidCallback onAddStock;
  final VoidCallback onGenerateReport;

  @override
  Widget build(BuildContext context) {
    // IntrinsicHeight matches the three tiles to the tallest of them. A
    // stretched Row on its own would be handed an unbounded height by the
    // dashboard's ListView and fail to lay out.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: ActionTileButton(
              icon: Icons.shopping_bag_outlined,
              label: 'New Sale',
              caption: '(POS +)',
              style: ActionTileStyle.filled,
              onTap: onNewSale,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: ActionTileButton(
              icon: Icons.add,
              label: 'Add Stock',
              caption: '(Stock in)',
              iconBackground: AppColors.primaryTint,
              iconColor: AppColors.primary,
              onTap: onAddStock,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: ActionTileButton(
              icon: Icons.description_outlined,
              label: 'Report',
              caption: '(Export PDF)',
              iconBackground: AppColors.accentTint,
              iconColor: AppColors.accentText,
              onTap: onGenerateReport,
            ),
          ),
        ],
      ),
    );
  }
}
