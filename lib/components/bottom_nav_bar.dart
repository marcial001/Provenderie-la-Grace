import 'package:flutter/material.dart';

import '../navigation/app_section.dart';
import '../state/app_state.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// The flat, five-item navigation bar shared by every screen.
///
/// Replaces the earlier raised centre button with the wireframe's layout: five
/// equal items in one row, the active one in forest green with a dot beneath
/// it, and the POS item carrying the live cart-count badge.
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSpacing.navBarHeight,
          child: Row(
            children: AppSection.values.map((AppSection section) {
              final bool isActive = state.section == section;
              return Expanded(
                child: _NavItem(
                  section: section,
                  isActive: isActive,
                  badgeCount:
                      section == AppSection.pos ? state.cartItemCount : 0,
                  onTap: () => state.selectSection(section),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.section,
    required this.isActive,
    required this.badgeCount,
    required this.onTap,
  });

  final AppSection section;
  final bool isActive;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color =
        isActive ? AppColors.primary : AppColors.textSubtle;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Icon(
                isActive ? section.activeIcon : section.icon,
                size: 20,
                color: color,
              ),
              if (badgeCount > 0)
                Positioned(
                  top: -5,
                  right: -7,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 15),
                    height: 15,
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: AppColors.alert,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$badgeCount',
                      style: AppText.codeChip.copyWith(color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            section.label,
            style: AppText.navLabel.copyWith(
              color: color,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              fontVariations: <FontVariation>[
                FontVariation('wght', isActive ? 800 : 600),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          // Active marker dot, mirroring the wireframe's underline dot.
          Container(
            width: 5,
            height: 5,
            margin: const EdgeInsets.only(top: AppSpacing.xxs),
            decoration: BoxDecoration(
              color: isActive ? AppColors.primary : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}
