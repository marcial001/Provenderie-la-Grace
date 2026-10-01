import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

/// The three dashboard shortcuts: New Sale, Add Stock and Generate Report.
class QuickActions extends StatelessWidget {
  const QuickActions({
    super.key,
    this.onNewSale,
    this.onAddStock,
    this.onGenerateReport,
  });

  final VoidCallback? onNewSale;
  final VoidCallback? onAddStock;
  final VoidCallback? onGenerateReport;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: _ActionTile(
                icon: Icons.add_shopping_cart,
                label: 'New Sale',
                filled: true,
                onTap: onNewSale,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _ActionTile(
                icon: Icons.add_box_outlined,
                label: 'Add Stock',
                filled: false,
                onTap: onAddStock,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onGenerateReport,
            icon: const Icon(Icons.description_outlined, size: 19),
            label: const Text('Generate Report'),
          ),
        ),
      ],
    );
  }
}

/// A compact, tappable shortcut tile.
class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.filled,
    this.onTap,
  });

  final IconData icon;
  final String label;

  /// Filled tiles use the primary green; others use a white surface.
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = filled ? Colors.white : AppColors.primary;

    return Material(
      color: filled ? AppColors.primary : AppColors.surface,
      borderRadius: AppRadius.cardBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardBorder,
        child: Container(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            border: filled ? null : Border.all(color: AppColors.border),
          ),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 22, color: foreground),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: AppText.bodyStrong.copyWith(color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
