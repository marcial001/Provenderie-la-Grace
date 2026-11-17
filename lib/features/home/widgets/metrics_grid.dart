import 'package:flutter/material.dart';

import '../../../components/metric_card.dart';
import '../../../components/sales_eye_toggle.dart';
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
    this.isCashier = false,
    this.salesCount = 0,
    this.isSalesVisible = true,
    this.onToggleSalesVisibility,
  });

  final DashboardMetrics metrics;

  /// Opens the Inventory screen when the critical card is tapped.
  final VoidCallback onCriticalTap;

  /// Whether the active operator is a cashier (hides sensitive margins).
  final bool isCashier;

  /// Number of sales rung up today by the cashier.
  final int salesCount;

  /// Whether sales totals should be rendered or masked with dots.
  final bool isSalesVisible;

  /// Callback to toggle sales visibility on tap.
  final VoidCallback? onToggleSalesVisibility;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        _MetricRow(
          left: MetricCard(
            label: 'Ventes du jour',
            value: isSalesVisible
                ? formatAmount(metrics.salesTodayXaf)
                : '••••••',
            unit: isSalesVisible ? 'FCFA' : null,
            unitColor: AppColors.primary,
            caption: '+${metrics.salesDeltaPercent}% vs hier',
            captionColor: AppColors.success,
            icon: Icons.trending_up,
            iconColor: AppColors.primary,
            iconBackground: AppColors.primaryTint,
            action: onToggleSalesVisibility != null
                ? SalesEyeToggle(
                    isVisible: isSalesVisible,
                    onToggle: onToggleSalesVisibility!,
                  )
                : null,
          ),
          right: MetricCard(
            label: 'Stock total',
            value: formatQuantityValue(metrics.totalStockKg),
            unit: 'KG',
            unitColor: AppColors.info,
            caption: '${metrics.activeReferences} références actives',
            icon: Icons.inventory_2_outlined,
            iconColor: AppColors.info,
            iconBackground: AppColors.infoTint,
          ),
        ),
        const SizedBox(height: AppSpacing.s10),
        _MetricRow(
          left: MetricCard(
            label: 'Stock critique',
            value: '${metrics.criticalCount}',
            badge: metrics.criticalCount <= 1 ? 'article' : 'articles',
            caption: 'Seuil minimum atteint',
            captionColor: AppColors.alert,
            icon: Icons.warning_amber_rounded,
            iconColor: AppColors.alert,
            iconBackground: AppColors.alertTint,
            borderColor: AppColors.alertBorder,
            onTap: onCriticalTap,
          ),
          right: isCashier
              ? MetricCard(
                  label: 'Tickets du jour',
                  value: '$salesCount',
                  badge: salesCount <= 1 ? 'vente' : 'ventes',
                  caption: 'Session comptoir active',
                  captionColor: AppColors.success,
                  icon: Icons.receipt_long_outlined,
                  iconColor: AppColors.accent,
                  iconBackground: AppColors.accentTint,
                )
              : MetricCard(
                  label: 'Bénéfice estimé',
                  value: formatAmount(metrics.profitTodayXaf),
                  unit: 'FCFA',
                  unitColor: AppColors.accentText,
                  caption: 'Marge moyenne : ${metrics.averageMarginPercent}%',
                  captionColor: AppColors.accentText,
                  icon: Icons.payments_outlined,
                  iconColor: AppColors.accent,
                  iconBackground: AppColors.accentTint,
                ),
        ),
      ],
    );
  }
}

/// Two cards side by side, both as tall as the taller one.
///
/// The `IntrinsicHeight` matters: these rows live inside a `ListView`, so a
/// stretched `Row` on its own would be handed an unbounded height and fail to
/// lay out.
class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: left),
          const SizedBox(width: AppSpacing.s10),
          Expanded(child: right),
        ],
      ),
    );
  }
}
