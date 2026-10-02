import 'package:flutter/material.dart';

import '../../../components/metric_card.dart';
import '../../../components/status_badge.dart';
import '../../../models/dashboard_metrics.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../utils/currency.dart';

/// 2 x 2 grid of the dashboard key figures.
class MetricsGrid extends StatelessWidget {
  const MetricsGrid({super.key, required this.metrics});

  final DashboardMetrics metrics;

  /// Height of a single card row.
  static const double _rowHeight = 146;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SizedBox(
          height: _rowHeight,
          child: Row(
            children: <Widget>[
              Expanded(
                child: MetricCard(
                  icon: Icons.payments_outlined,
                  label: 'Total Sales Today',
                  value: formatXaf(metrics.salesTodayXaf),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: MetricCard(
                  icon: Icons.inventory_2_outlined,
                  label: 'Total Items in Stock',
                  value: formatKg(metrics.totalStockKg),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: _rowHeight,
          child: Row(
            children: <Widget>[
              Expanded(
                child: MetricCard(
                  icon: Icons.warning_amber_rounded,
                  label: 'Low Stock Items',
                  value: '${metrics.lowStockCount}',
                  highlighted: true,
                  iconColor: AppColors.alert,
                  iconBackground: AppColors.surface,
                  trailing: const StatusBadge(
                    label: 'Low',
                    foreground: AppColors.alert,
                    background: AppColors.surface,
                    icon: Icons.arrow_downward_rounded,
                    compact: true,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: MetricCard(
                  icon: Icons.trending_up_rounded,
                  label: "Today's Profit",
                  value: formatXaf(metrics.profitTodayXaf),
                  iconColor: AppColors.success,
                  iconBackground: AppColors.successTint,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
