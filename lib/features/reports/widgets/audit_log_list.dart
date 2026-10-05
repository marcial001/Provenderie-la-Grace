import 'package:flutter/material.dart';

import '../../../components/section_heading.dart';
import '../../../models/audit_entry.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';
import '../../../utils/date_format.dart';

/// The audit log card at the bottom of the Reports screen.
///
/// Lists every recorded operation newest-first, with an icon per action type,
/// the operator, the time and the amount where there is one. Traceability is a
/// stated requirement, so this view is the shop's paper trail.
class AuditLogList extends StatelessWidget {
  const AuditLogList({super.key, required this.entries});

  final List<AuditEntry> entries;

  /// Colour used for a given action type's icon tile.
  static Color colorFor(AuditActionType type) {
    switch (type) {
      case AuditActionType.sale:
        return AppColors.primary;
      case AuditActionType.stockAdd:
        return AppColors.info;
      case AuditActionType.priceOverride:
        return AppColors.accent;
      case AuditActionType.export:
        return AppColors.textSubtle;
    }
  }

  /// Background of that icon tile.
  static Color backgroundFor(AuditActionType type) {
    switch (type) {
      case AuditActionType.sale:
        return AppColors.primaryTint;
      case AuditActionType.stockAdd:
        return AppColors.infoTint;
      case AuditActionType.priceOverride:
        return AppColors.accentTint;
      case AuditActionType.export:
        return AppColors.chipBackground;
    }
  }

  /// Icon representing an action type.
  static IconData iconFor(AuditActionType type) {
    switch (type) {
      case AuditActionType.sale:
        return Icons.shopping_bag_outlined;
      case AuditActionType.stockAdd:
        return Icons.inventory_2_outlined;
      case AuditActionType.priceOverride:
        return Icons.edit_outlined;
      case AuditActionType.export:
        return Icons.description_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionHeading(
            title: 'Audit log',
            padding: EdgeInsets.zero,
            trailing: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s6,
                vertical: 1,
              ),
              decoration: BoxDecoration(
                color: AppColors.chipBackground,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                '${entries.length}',
                style: AppText.codeChip.copyWith(color: AppColors.textStrong),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(
                'No operations recorded yet.',
                style: AppText.caption,
                textAlign: TextAlign.center,
              ),
            )
          else
            for (int index = 0; index < entries.length; index++)
              _AuditRow(
                entry: entries[index],
                showDivider: index != entries.length - 1,
              ),
        ],
      ),
    );
  }
}

/// One operation in the log.
class _AuditRow extends StatelessWidget {
  const _AuditRow({required this.entry, required this.showDivider});

  /// Width reserved for the amount column. Fixing it keeps the figures aligned
  /// down the log and stops a wrapping description from running into them.
  static const double _amountWidth = 84;

  final AuditEntry entry;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AuditLogList.backgroundFor(entry.type),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  AuditLogList.iconFor(entry.type),
                  size: 13,
                  color: AuditLogList.colorFor(entry.type),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      entry.action,
                      style: AppText.itemTitleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${formatShortClockTime(entry.timestamp)}  -  '
                      '${entry.userName}',
                      style: AppText.metaMono,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (entry.totalXaf != null) ...<Widget>[
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  width: _amountWidth,
                  child: Text(
                    formatXaf(entry.totalXaf!),
                    style: AppText.figure.copyWith(
                      color: AppColors.primary,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}
