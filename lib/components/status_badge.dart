import 'package:flutter/material.dart';

import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

/// A small pill used across the app for stock status, roles and counters.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
    this.icon,
    this.compact = false,
  });

  final String label;
  final Color foreground;
  final Color background;

  /// Optional leading icon (preferred over emoji in UI).
  final IconData? icon;

  /// Tightens padding and font for use inside dense list rows.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double gap = compact ? 4 : 6;
    final double fontSize = compact ? 11 : 12;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm : AppSpacing.md,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.chipBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: fontSize + 2, color: foreground),
            SizedBox(width: gap),
          ],
          Text(
            label,
            style: AppText.label.copyWith(
              color: foreground,
              fontSize: fontSize,
            ),
          ),
        ],
      ),
    );
  }
}
