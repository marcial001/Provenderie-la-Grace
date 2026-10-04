import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

/// The "Quick add (KG)" selector at the top of the POS screen.
///
/// Picking a preset changes how many kilograms each product button adds, which
/// is how the wireframe speeds up selling whole bags.
class QuickAddSelector extends StatelessWidget {
  const QuickAddSelector({
    super.key,
    required this.selectedKg,
    required this.onSelected,
  });

  /// Preset quantities offered, in kilograms.
  static const List<int> presets = <int>[10, 25, 50, 100];

  /// Currently selected quantity.
  final int selectedKg;

  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.shopping_bag_outlined,
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              'Quick add (KG):',
              style: AppText.bodyStrong,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          for (final int preset in presets)
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.xs),
              child: _PresetButton(
                kg: preset,
                isSelected: preset == selectedKg,
                onTap: () => onSelected(preset),
              ),
            ),
        ],
      ),
    );
  }
}

class _PresetButton extends StatelessWidget {
  const _PresetButton({
    required this.kg,
    required this.isSelected,
    required this.onTap,
  });

  final int kg;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Ink(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s10,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.chipBackground,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Text(
            '+$kg',
            style: AppText.badge.copyWith(
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
