import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// How an [ActionTileButton] is painted.
enum ActionTileStyle {
  /// Solid forest green with white text — the primary action.
  filled,

  /// White card with a slate outline — secondary actions.
  outlined,
}

/// One of the three dashboard "Quick Actions" buttons.
///
/// The wireframe stacks a circular icon, a bold label and a small grey caption;
/// the filled variant is the primary action, the other two are outlined cards.
class ActionTileButton extends StatelessWidget {
  const ActionTileButton({
    super.key,
    required this.icon,
    required this.label,
    required this.caption,
    required this.onTap,
    this.style = ActionTileStyle.outlined,
    this.iconColor,
    this.iconBackground,
  });

  final IconData icon;

  /// Bold label, e.g. "New Sale".
  final String label;

  /// Small grey hint under the label, e.g. "(POS +)".
  final String caption;

  final VoidCallback onTap;

  final ActionTileStyle style;

  /// Icon colour; defaults suit each style.
  final Color? iconColor;

  /// Circle behind the icon; defaults suit each style.
  final Color? iconBackground;

  @override
  Widget build(BuildContext context) {
    final bool isFilled = style == ActionTileStyle.filled;
    final Color foreground =
        isFilled ? Colors.white : AppColors.textPrimary;
    final Color effectiveIconColor = iconColor ??
        (isFilled ? AppColors.accentBright : AppColors.primary);
    final Color effectiveIconBackground = iconBackground ??
        (isFilled
            ? Colors.white.withValues(alpha: 0.15)
            : AppColors.primaryTint);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardBorder,
        child: Ink(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: isFilled ? AppColors.primary : AppColors.surface,
            borderRadius: AppRadius.cardBorder,
            border: Border.all(
              color: isFilled ? AppColors.primaryDark : AppColors.border,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: effectiveIconBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 16, color: effectiveIconColor),
              ),
              const SizedBox(height: AppSpacing.s6),
              Text(
                label,
                style: AppText.button.copyWith(color: foreground),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                caption,
                style: AppText.micro.copyWith(
                  color: isFilled
                      ? AppColors.onPrimaryMuted
                      : AppColors.textSubtle,
                ),
                textAlign: TextAlign.center,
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
