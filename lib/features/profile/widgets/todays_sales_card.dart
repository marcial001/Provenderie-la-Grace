import 'package:flutter/material.dart';

import '../../../components/sales_eye_toggle.dart';
import '../../../models/dashboard_metrics.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';

/// The "Today's sales" card on the Profile screen.
///
/// A forest-filled panel repeating the day's takings for the signed-in operator,
/// plus the two figures the wireframe pairs with it: total weight sold and the
/// average value of a sale.
class TodaysSalesCard extends StatelessWidget {
  const TodaysSalesCard({
    super.key,
    required this.metrics,
    required this.salesCount,
    required this.soldKg,
    this.isSalesVisible = true,
    this.onToggleSalesVisibility,
  });

  final DashboardMetrics metrics;

  /// Number of sales recorded today, used for the average.
  final int salesCount;

  /// Combined weight sold today, in kilograms.
  final double soldKg;

  /// Whether the sales figure is visible or obscured.
  final bool isSalesVisible;

  /// Optional toggle callback for hiding or revealing sales.
  final VoidCallback? onToggleSalesVisibility;

  /// Average value of one sale, or zero when nothing has been sold.
  static int averageSaleXaf(int totalXaf, int salesCount) =>
      salesCount <= 0 ? 0 : (totalXaf / salesCount).round();

  @override
  Widget build(BuildContext context) {
    final int average = averageSaleXaf(metrics.salesTodayXaf, salesCount);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.primaryDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.trending_up,
                size: 15,
                color: AppColors.accentBright,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  "TODAY'S SALES",
                  style: AppText.sectionLabel.copyWith(
                    color: AppColors.onPrimaryMuted,
                  ),
                ),
              ),
              if (onToggleSalesVisibility != null) ...<Widget>[
                SalesEyeToggle(
                  isVisible: isSalesVisible,
                  onToggle: onToggleSalesVisibility!,
                  color: AppColors.onPrimaryMuted,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(
                '+${metrics.salesDeltaPercent}%',
                style: AppText.badge.copyWith(color: AppColors.accentBright),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: isSalesVisible
                        ? formatAmount(metrics.salesTodayXaf)
                        : '••••••',
                    style: AppText.total.copyWith(color: Colors.white),
                  ),
                  if (isSalesVisible)
                    TextSpan(
                      text: '  XAF',
                      style: AppText.caption.copyWith(
                        color: AppColors.onPrimaryMuted,
                      ),
                    ),
                ],
              ),
              maxLines: 1,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.primarySurface),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: _MiniStat(label: 'SALES', value: '$salesCount'),
              ),
              Expanded(
                child: _MiniStat(
                  label: 'WEIGHT SOLD',
                  value: '${formatQuantityValue(soldKg)} KG',
                ),
              ),
              Expanded(
                child: _MiniStat(
                  label: 'AVG SALE',
                  value: formatAmount(average),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One small figure in the sales card footer.
class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: AppText.metricLabel.copyWith(
            fontSize: 9,
            color: AppColors.onPrimaryMuted,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 1),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppText.figure.copyWith(color: Colors.white),
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}
