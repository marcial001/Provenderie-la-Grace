import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// The small red pill that reports "how many items".
///
/// Used by the navigation bar's POS item and by the floating basket button, so
/// the two places that count cart lines can never drift apart in colour,
/// rounding or the way a count of zero is handled.
class CountBadge extends StatelessWidget {
  const CountBadge({
    super.key,
    required this.count,
    this.height = 15,
    this.textStyle,
  });

  /// Number shown in the pill. A count of zero renders nothing at all.
  final int count;

  /// Height of the pill; the width grows to fit once the count needs it.
  final double height;

  /// Label style; defaults to the compact chip style the navigation bar uses.
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return const SizedBox.shrink();
    }

    return Container(
      constraints: BoxConstraints(minWidth: height),
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.alert,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      alignment: Alignment.center,
      child: Text(
        '$count',
        style: (textStyle ?? AppText.codeChip).copyWith(color: Colors.white),
      ),
    );
  }
}
