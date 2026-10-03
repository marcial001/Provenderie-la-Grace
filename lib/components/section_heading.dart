import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// An uppercase section title with an optional trailing action.
///
/// Matches the wireframe's `text-xs font-bold uppercase tracking-wider` captions
/// such as "QUICK ACTIONS" and "STOCK PREVIEW", including the right-hand link
/// ("See all (8) →").
class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.trailing,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
  });

  final String title;

  /// Optional widget pinned to the right, typically a text link or a pill.
  final Widget? trailing;

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              title.toUpperCase(),
              style: AppText.sectionLabel.copyWith(color: AppColors.textSubtle),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
