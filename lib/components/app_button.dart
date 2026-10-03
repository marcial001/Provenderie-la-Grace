import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Visual weight of an [AppButton].
enum AppButtonVariant {
  /// Solid forest green — primary actions such as "Confirm sale".
  primary,

  /// Light slate fill — neutral actions such as "Cancel".
  secondary,

  /// Dark charcoal fill, used by the profile dialog's dismiss button.
  dark,
}

/// The app's standard button.
///
/// Covers the wireframe's three button treatments (`bg-[#1B4D3E]`,
/// `bg-slate-100` and `bg-slate-900`) as well as the large full-width action,
/// which additionally uppercases and letter-spaces its label.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.expand = true,
    this.emphasised = false,
    this.enabled = true,
  });

  final String label;

  /// Called when tapped; when null the button renders disabled.
  final VoidCallback? onPressed;

  final AppButtonVariant variant;

  /// Optional leading icon.
  final IconData? icon;

  /// Optional trailing icon, e.g. the arrow on "Confirm sale".
  final IconData? trailingIcon;

  /// Stretch to the full width of the parent.
  final bool expand;

  /// Use the large uppercase treatment of the checkout action.
  final bool emphasised;

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = enabled && onPressed != null;

    final Color background;
    final Color foreground;
    final Color borderColor;
    switch (variant) {
      case AppButtonVariant.primary:
        background = isEnabled ? AppColors.primary : AppColors.chipBackground;
        foreground = isEnabled ? Colors.white : AppColors.textMuted;
        borderColor = isEnabled ? AppColors.primaryDark : AppColors.border;
      case AppButtonVariant.secondary:
        background = AppColors.chipBackground;
        foreground = AppColors.textStrong;
        borderColor = AppColors.border;
      case AppButtonVariant.dark:
        background = AppColors.textPrimary;
        foreground = Colors.white;
        borderColor = AppColors.textPrimary;
    }

    final TextStyle textStyle = emphasised
        ? AppText.buttonStrong
        : AppText.button;
    final Color iconColor = variant == AppButtonVariant.primary && isEnabled
        ? AppColors.accentBright
        : foreground;

    return Opacity(
      opacity: isEnabled ? 1 : 0.9,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isEnabled ? onPressed : null,
          borderRadius: AppRadius.controlBorder,
          child: Ink(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: emphasised ? AppSpacing.md : AppSpacing.s10,
            ),
            decoration: BoxDecoration(
              color: background,
              borderRadius: AppRadius.controlBorder,
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: 16, color: iconColor),
                  const SizedBox(width: AppSpacing.s6),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: textStyle.copyWith(color: foreground),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (trailingIcon != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.s6),
                  Icon(trailingIcon, size: 16, color: iconColor),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
