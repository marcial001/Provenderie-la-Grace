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
    final bool isFr = Localizations.localeOf(context).languageCode == 'fr';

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
              label: isFr ? 'Nouvelle vente' : 'New Sale',
              caption: isFr ? '(Caisse +)' : '(POS +)',
              style: ActionTileStyle.filled,
              onTap: onNewSale,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: ActionTileButton(
              icon: Icons.add,
              label: isFr ? 'Entrée stock' : 'Add Stock',
              caption: isFr ? '(Arrivage)' : '(Restock)',
              iconBackground: AppColors.primaryTint,
              iconColor: AppColors.primary,
              onTap: onAddStock,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: ActionTileButton(
              icon: Icons.description_outlined,
              label: isFr ? 'Rapports' : 'Reports',
              caption: isFr ? '(Clôture Z)' : '(Z Report)',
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
