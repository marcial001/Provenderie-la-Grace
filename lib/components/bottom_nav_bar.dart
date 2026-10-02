import 'package:flutter/material.dart';

import '../navigation/app_section.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Global bottom navigation bar.
///
/// Five destinations in one row: Home and Inventory on the left, Reports and
/// Profile on the right, and a noticeably larger circular "New Sale" button in
/// the centre that rises above the bar's top edge.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.current,
    required this.onSelect,
  });

  final AppSection current;
  final ValueChanged<AppSection> onSelect;

  /// Diameter of the raised centre button.
  static const double _centreSize = 64;

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return SizedBox(
      height: AppSpacing.navBarTotalHeight + bottomInset,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: AppSpacing.navBarHeight + bottomInset,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.xl),
                ),
                border: const Border(top: BorderSide(color: AppColors.border)),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.textPrimary.withValues(alpha: 0.06),
                    blurRadius: 18,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomInset,
            height: AppSpacing.navBarHeight,
            child: Row(
              children: <Widget>[
                _buildItem(AppSection.home),
                _buildItem(AppSection.inventory),
                const SizedBox(width: _centreSize + 20),
                _buildItem(AppSection.reports),
                _buildItem(AppSection.profile),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: _CentreButton(
                size: _centreSize,
                selected: current == AppSection.sale,
                onTap: () => onSelect(AppSection.sale),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(AppSection section) {
    return Expanded(
      child: _NavItem(
        section: section,
        selected: current == section,
        onTap: () => onSelect(section),
      ),
    );
  }
}

/// A regular (non-centre) navigation destination.
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.section,
    required this.selected,
    required this.onTap,
  });

  final AppSection section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? AppColors.primary : AppColors.textMuted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(selected ? section.activeIcon : section.icon, size: 23, color: color),
          const SizedBox(height: 3),
          Text(
            section.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.label.copyWith(
              color: color,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// The enlarged circular centre destination, raised above the bar.
class _CentreButton extends StatelessWidget {
  const _CentreButton({
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // The circle and its label are both part of the tap target.
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary,
              border: Border.all(color: AppColors.surface, width: 4),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 5),
          Text(
            AppSection.sale.label,
            style: AppText.label.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
