import 'package:flutter/material.dart';

import '../../../models/report_metric.dart';
import '../../../models/revenue_point.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';

/// The row of headline figures under the Reports chart.
///
/// Three small cards — total revenue, total volume and the best performing
/// point — recomputed from whatever series the selected period supplies.
class ReportKpiRow extends StatelessWidget {
  const ReportKpiRow({super.key, required this.points, required this.metric});

  final List<RevenuePoint> points;

  /// The series the operator is currently focused on, used for the third card.
  final ReportMetric metric;

  /// Sum of the money column, in XAF.
  static int totalRevenue(List<RevenuePoint> points) =>
      points.fold<int>(0, (int sum, RevenuePoint p) => sum + p.revenueXaf);

  /// Sum of the volume column, in kilograms.
  static double totalVolume(List<RevenuePoint> points) => points.fold<double>(
        0,
        (double sum, RevenuePoint p) => sum + p.quantityKg,
      );

  /// The point with the highest value for [metric], or null when empty.
  static RevenuePoint? bestPoint(
    List<RevenuePoint> points,
    ReportMetric metric,
  ) {
    if (points.isEmpty) {
      return null;
    }
    return points.reduce((RevenuePoint a, RevenuePoint b) {
      final double aValue = metric == ReportMetric.revenue
          ? a.revenueXaf.toDouble()
          : a.quantityKg;
      final double bValue = metric == ReportMetric.revenue
          ? b.revenueXaf.toDouble()
          : b.quantityKg;
      return bValue > aValue ? b : a;
    });
  }

  @override
  Widget build(BuildContext context) {
    final RevenuePoint? best = bestPoint(points, metric);
    final String bestValue = best == null
        ? '-'
        : metric == ReportMetric.revenue
            ? formatAmount(best.revenueXaf)
            : formatQuantityValue(best.quantityKg);

    // IntrinsicHeight equalises the three cards; a stretched Row inside a
    // ListView would otherwise be handed an unbounded height.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: _KpiCard(
              label: 'Revenue',
              value: formatAmount(totalRevenue(points)),
              unit: 'XAF',
              unitColor: AppColors.primary,
              icon: Icons.payments_outlined,
              iconColor: AppColors.primary,
              iconBackground: AppColors.primaryTint,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _KpiCard(
              label: 'Volume',
              value: formatQuantityValue(totalVolume(points)),
              unit: 'KG',
              unitColor: AppColors.info,
              icon: Icons.scale_outlined,
              iconColor: AppColors.info,
              iconBackground: AppColors.infoTint,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _KpiCard(
              label: 'Best',
              value: bestValue,
              unit: best == null ? null : metric.unit,
              unitColor: AppColors.accentText,
              icon: Icons.trending_up,
              iconColor: AppColors.accent,
              iconBackground: AppColors.accentTint,
              caption: best?.label,
            ),
          ),
        ],
      ),
    );
  }
}

/// One small figure card in the KPI row.
class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    this.unit,
    this.unitColor,
    this.caption,
  });

  final String label;
  final String value;
  final String? unit;
  final Color? unitColor;
  final String? caption;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.controlBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label.toUpperCase(),
            style: AppText.metricLabel.copyWith(fontSize: 10),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              unit == null ? value : '$value $unit',
              style: AppText.figure.copyWith(
                color: unitColor ?? AppColors.textPrimary,
              ),
              maxLines: 1,
            ),
          ),
          if (caption != null)
            Text(
              caption!,
              style: AppText.captionSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }
}
