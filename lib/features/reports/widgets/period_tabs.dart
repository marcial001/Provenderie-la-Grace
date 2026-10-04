import 'package:flutter/material.dart';

import '../../../models/report_period.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

/// The Daily / Weekly / Monthly / Yearly selector at the top of Reports.
///
/// A single segmented control: the active period sits on a white pill raised
/// from a slate track, exactly as the wireframe renders it.
class PeriodTabs extends StatelessWidget {
  const PeriodTabs({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ReportPeriod selected;
  final ValueChanged<ReportPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: AppColors.chipBackground,
        borderRadius: AppRadius.controlBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: ReportPeriod.values.map((ReportPeriod period) {
          final bool isSelected = period == selected;
          return Expanded(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onSelected(period),
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: Ink(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.s6,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.surface
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    boxShadow: isSelected
                        ? <BoxShadow>[
                            BoxShadow(
                              color: AppColors.textPrimary
                                  .withValues(alpha: 0.08),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    period.label,
                    textAlign: TextAlign.center,
                    style: AppText.button.copyWith(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSubtle,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
