import 'package:flutter/material.dart';

import '../../../components/avatar_circle.dart';
import '../../../models/avatar_preset.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

/// The grid of selectable avatars, shown in a bottom sheet.
///
/// Avatars are curated colour-and-icon presets rather than photographs, so the
/// picker renders identically offline. Tapping a preset applies it immediately
/// and pops the sheet.
class AvatarPickerSheet extends StatelessWidget {
  const AvatarPickerSheet({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;

  /// Called with the index of the chosen preset.
  final ValueChanged<int> onSelected;

  /// Columns in the preset grid.
  static const int columns = 3;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text('Choose your avatar', style: AppText.brand),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                  tooltip: 'Close',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 0.95,
              children: <Widget>[
                for (int index = 0;
                    index < kAvatarPresets.length;
                    index++)
                  _PresetTile(
                    preset: kAvatarPresets[index],
                    index: index,
                    isSelected: index == selectedIndex,
                    onTap: () {
                      onSelected(index);
                      Navigator.of(context).pop();
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One selectable preset in the grid.
class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.preset,
    required this.index,
    required this.isSelected,
    required this.onTap,
  });

  final AvatarPreset preset;
  final int index;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.controlBorder,
        child: Ink(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryTint : AppColors.surface,
            borderRadius: AppRadius.controlBorder,
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AvatarCircle(
                presetIndex: index,
                size: 44,
                showRing: false,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                preset.name,
                style: AppText.captionSmall.copyWith(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSubtle,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
