import 'package:flutter/material.dart';

import '../../../components/metric_card.dart';
import '../../../models/dashboard_metrics.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../utils/currency.dart';

/// The dashboard's 2 × 2 grid of headline measures.
///
/// Four cards, two per row, exactly as the wireframe lays them out: sales and
/// stock on the first row, critical stock and profit on the second. The
/// critical card is outlined in red and taps through to Inventory.
class MetricsGrid extends StatelessWidget {
  const MetricsGrid({
    super.key,
    required this.metrics,
    required this.onCriticalTap,
  });

  final DashboardMetrics metrics;

  /// Opens the Inventory screen when the critical card is tapped.
  final VoidCallback onCriticalTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        // `IntrinsicHeight` lets both cards match the taller one without asking
        // for an unbounded height (a stretched Row inside a ListView would).
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: MetricCard(
                  label: 'Sales today',
                value: formatAmount(metrics.salesTodayXaf),
                unit: 'FCFA',
                unitColor: AppColors.primary,
                caption: '+${metrics.salesDeltaPercent}% vs yesterday',
                captionColor: AppColors.success,
                icon: Icons.trending_up,
                iconColor: AppColors.primary,
                iconBackground: AppColors.primaryTint,
              ),
            ),
            const SizedBox(width: AppSpacing.s10),
            Expanded(
              child: MetricCard(
                label: 'Total stock',
                value: formatQuantityValue(metrics.totalStockKg),
                unit: 'KG',
                unitColor: AppColors.info,
                caption: '${metrics.activeReferences} active references',
                icon: Icons.inventory_2_outlined,
                iconColor: AppColors.info,
                iconBackground: AppColors.infoTint,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: MetricCard(
                label: 'Critical stock',
                value: '${metrics.criticalCount}',
                badge: metrics.criticalCount == 1 ? 'item' : 'items',
                caption: 'Minimum threshold reached',
                captionColor: AppColors.alert,
                icon: Icons.warning_amber_rounded,
                iconColor: AppColors.alert,
                iconBackground: AppColors.alertTint,
                borderColor: AppColors.alertBorder,
                onTap: onCriticalTap,
              ),
            ),
            const SizedBox(width: AppSpacing.s10),
            Expanded(
              child: MetricCard(
                label: 'Estimated profit',
                value: formatAmount(metrics.profitTodayXaf),
                unit: 'FCFA',
                unitColor: AppColors.accentText,
                caption: 'Average margin: ${metrics.averageMarginPercent}%',
                captionColor: AppColors.accentText,
                icon: Icons.payments_outlined,
                iconColor: AppColors.accent,
                iconBackground: AppColors.accentTint,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
