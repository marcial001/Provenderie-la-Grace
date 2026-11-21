import 'package:flutter/material.dart';

import '../../../components/metric_card.dart';
import '../../../components/sales_eye_toggle.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../models/dashboard_metrics.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../utils/currency.dart';

/// The dashboard's 2 × 2 grid of headline measures.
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
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isFr = Localizations.localeOf(context).languageCode == 'fr';

    return Column(
      children: <Widget>[
        _MetricRow(
          left: MetricCard(
            label: l10n.salesToday,
            value: isSalesVisible
                ? formatAmount(metrics.salesTodayXaf)
                : '••••••',
            unit: isSalesVisible ? 'FCFA' : null,
            unitColor: AppColors.primary,
            caption: isFr
                ? '+${metrics.salesDeltaPercent}% vs hier'
                : '+${metrics.salesDeltaPercent}% vs yesterday',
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
            label: isFr ? 'Stock total' : 'Total Stock',
            value: formatQuantityValue(metrics.totalStockKg),
            unit: 'KG',
            unitColor: AppColors.info,
            caption: isFr
                ? '${metrics.activeReferences} références actives'
                : '${metrics.activeReferences} active products',
            icon: Icons.inventory_2_outlined,
            iconColor: AppColors.info,
            iconBackground: AppColors.infoTint,
          ),
        ),
        const SizedBox(height: AppSpacing.s10),
        _MetricRow(
          left: MetricCard(
            label: metrics.criticalCount > 0
                ? (isFr ? 'Stock critique' : 'Critical Stock')
                : (isFr ? 'Stock optimal' : 'Stock status'),
            value: '${metrics.criticalCount}',
            badge: metrics.criticalCount > 0
                ? (metrics.criticalCount <= 1
                    ? (isFr ? 'article' : 'item')
                    : (isFr ? 'articles' : 'items'))
                : (isFr ? 'alerte' : 'alert'),
            caption: metrics.criticalCount > 0
                ? (isFr ? 'Seuil minimum atteint' : 'Minimum threshold reached')
                : (isFr ? 'Aucun épuisement' : 'All levels optimal'),
            captionColor: metrics.criticalCount > 0
                ? AppColors.alert
                : const Color(0xFF059669),
            icon: metrics.criticalCount > 0
                ? Icons.warning_amber_rounded
                : Icons.check_circle_outline,
            iconColor: metrics.criticalCount > 0
                ? AppColors.alert
                : const Color(0xFF059669),
            iconBackground: metrics.criticalCount > 0
                ? AppColors.alertTint
                : const Color(0xFFECFDF5),
            borderColor: metrics.criticalCount > 0
                ? AppColors.alertBorder
                : const Color(0xFFA7F3D0),
            onTap: onCriticalTap,
          ),
          right: isCashier
              ? MetricCard(
                  label: isFr ? 'Tickets du jour' : 'Receipts today',
                  value: '$salesCount',
                  badge: salesCount <= 1
                      ? (isFr ? 'vente' : 'sale')
                      : (isFr ? 'ventes' : 'sales'),
                  caption: isFr
                      ? 'Session comptoir active'
                      : 'Active register session',
                  captionColor: AppColors.success,
                  icon: Icons.receipt_long_outlined,
                  iconColor: AppColors.accent,
                  iconBackground: AppColors.accentTint,
                )
              : MetricCard(
                  label: l10n.estimatedProfit,
                  value: formatAmount(metrics.profitTodayXaf),
                  unit: 'FCFA',
                  unitColor: AppColors.accentText,
                  caption: isFr
                      ? 'Marge moyenne : ${metrics.averageMarginPercent}%'
                      : 'Average margin: ${metrics.averageMarginPercent}%',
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
