import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// A single card in the dashboard's 2 × 2 metric grid.
///
/// Layout follows the wireframe: an uppercase caption with a tinted icon tile
/// on the top row, the figure in mono on the second row, and a small coloured
/// caption underneath ("+12% vs yesterday", "8 active references"…).
class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    this.unit,
    this.unitColor,
    this.badge,
    this.caption,
    this.captionColor,
    this.borderColor = AppColors.border,
    this.onTap,
    this.action,
  });

  /// Uppercase measure name, e.g. "SALES TODAY".
  final String label;

  /// The headline figure, already formatted.
  final String value;

  /// Small unit suffix shown next to the figure, e.g. "XAF" or "KG".
  final String? unit;

  /// Colour of the unit suffix.
  final Color? unitColor;

  /// Optional pill drawn beside the figure, e.g. "4 items".
  final String? badge;

  /// Icon inside the tinted tile.
  final IconData icon;

  /// Colour of that icon.
  final Color iconColor;

  /// Fill behind the icon.
  final Color iconBackground;

  /// Optional supporting line under the figure.
  final String? caption;

  /// Colour of the supporting line.
  final Color? captionColor;

  /// Card outline; the critical card uses an alert-red border.
  final Color borderColor;

  /// Makes the whole card tappable (the critical card jumps to Inventory).
  final VoidCallback? onTap;

  /// Optional action control (e.g. eye toggle icon) placed in the card header.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: borderColor),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: AppText.metricLabel,
                  maxLines: 2,
                ),
              ),
              if (action != null) ...<Widget>[
                const SizedBox(width: AppSpacing.xxs),
                action!,
              ],
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s6),
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Flexible(
                child: Text(
                  value,
                  style: AppText.metricValue,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (unit != null) ...<Widget>[
                const SizedBox(width: AppSpacing.xs),
                Text(
                  unit!,
                  style: AppText.captionSmall.copyWith(
                    color: unitColor ?? AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              if (badge != null) ...<Widget>[
                const SizedBox(width: AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.alertTint,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    badge!,
                    style: AppText.captionSmall.copyWith(
                      color: AppColors.alertDeep,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (caption != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              caption!,
              style: AppText.captionSmall.copyWith(
                color: captionColor ?? AppColors.textSubtle,
              ),
              maxLines: 2,
            ),
          ],
        ],
      ),
    );

    if (onTap == null) {
      return content;
    }
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.cardBorder,
      child: content,
    );
  }
}
