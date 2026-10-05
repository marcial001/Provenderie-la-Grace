import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../utils/currency.dart';

/// The "450 KG available" pill.
///
/// Green when a product is healthy, red when it is at or below its minimum
/// threshold — the single critical rule shared by every screen.
class StockBadge extends StatelessWidget {
  const StockBadge({
    super.key,
    required this.stockKg,
    required this.isCritical,
    this.showIcon = true,
    this.compact = false,
  });

  final double stockKg;

  /// Whether the product is at or below its minimum threshold.
  final bool isCritical;

  /// Draws a leading tick / warning glyph inside the pill.
  final bool showIcon;

  /// Tightens the padding for dense rows such as the dashboard preview.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final Color background =
        isCritical ? AppColors.alertTint : AppColors.successTint;
    final Color foreground =
        isCritical ? AppColors.alert : AppColors.primary;
    final Color border =
        isCritical ? AppColors.alertBorder : AppColors.successBorder;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 2 : 3,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (showIcon) ...<Widget>[
            Icon(
              isCritical ? Icons.error_outline : Icons.check_circle_outline,
              size: 13,
              color: foreground,
            ),
            const SizedBox(width: 4),
          ],
          // Flexible so the pill can shrink inside a constrained row rather
          // than overflowing it on a narrow handset.
          Flexible(
            child: Text(
              formatKg(stockKg),
              style: AppText.badge.copyWith(color: foreground),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
