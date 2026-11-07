import 'package:flutter/material.dart';

import '../../components/section_heading.dart';
import '../../data/mock_data.dart';
import '../../models/app_toast.dart';
import '../../models/audit_entry.dart';
import '../../models/report_metric.dart';
import '../../models/report_period.dart';
import '../../models/revenue_point.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/currency.dart';
import '../../utils/date_format.dart';
import 'widgets/audit_log_list.dart';
import 'widgets/export_buttons.dart';
import 'widgets/period_tabs.dart';
import 'widgets/report_kpi_row.dart';
import 'widgets/revenue_bar_chart.dart';

/// Reports Screen — Sales analysis and audit trail with Admin/Cashier separation.
///
/// For Admins: Full financial KPIs, revenue/quantity charts, period tabs,
/// export actions, and immutable system audit logs.
/// For Cashiers: Counter journal displaying personal shift takings, issued receipts,
/// and a transparent audit trail of Admin actions (incoming stock entries, price changes)
/// allowing the cashier to verify physical arrivals against declared manager restocks.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  ReportPeriod _period = ReportPeriod.daily;
  ReportMetric _metric = ReportMetric.revenue;

  void _export(String format) {
    AppStateScope.of(context).showToast(
      '$format export queued. Report generation is connected later.',
      kind: ToastKind.alert,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);

    if (state.isCashier) {
      return _buildCashierJournal(context, state);
    }

    final List<RevenuePoint> points =
        MockData.revenue[_period] ?? const <RevenuePoint>[];

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        // Header with Role Badge
        Row(
          children: <Widget>[
            const Expanded(
              child: Text(
                'Rapports & Analyses',
                style: AppText.screenTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.primary),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.admin_panel_settings_outlined,
                    size: 13,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Espace Gérant',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        PeriodTabs(
          selected: _period,
          onSelected: (ReportPeriod period) =>
              setState(() => _period = period),
        ),
        const SizedBox(height: AppSpacing.md),
        ReportKpiRow(points: points, metric: _metric),
        const SizedBox(height: AppSpacing.md),
        RevenueBarChart(
          points: points,
          metric: _metric,
          onMetricChanged: (ReportMetric metric) =>
              setState(() => _metric = metric),
        ),
        const SizedBox(height: AppSpacing.md),
        const SectionHeading(title: 'Export', padding: EdgeInsets.zero),
        const SizedBox(height: AppSpacing.sm),
        ExportButtons(
          onExportPdf: () => _export('PDF'),
          onExportExcel: () => _export('Excel (.xlsx)'),
        ),
        const SizedBox(height: AppSpacing.lg),
        AuditLogList(entries: state.auditLog),
      ],
    );
  }

  /// Cashier-specific session journal view with dual audit oversight on Admin operations.
  Widget _buildCashierJournal(BuildContext context, AppState state) {
    // 1. Cashier's own sales
    final List<AuditEntry> cashierSales = state.auditLog
        .where((AuditEntry e) => e.type == AuditActionType.sale)
        .toList();

    int totalCashXaf = 0;
    double totalSoldKg = 0;
    for (final AuditEntry entry in cashierSales) {
      totalCashXaf += entry.totalXaf ?? 0;
      totalSoldKg += entry.quantityKg ?? 0;
    }

    // 2. Admin operations audit (incoming stock additions, price changes, system logs)
    final List<AuditEntry> adminOperations = state.auditLog
        .where((AuditEntry e) =>
            e.type == AuditActionType.stockAdd ||
            e.type == AuditActionType.priceOverride ||
            e.type == AuditActionType.export ||
            (e.type != AuditActionType.sale && e.userName != state.operator.name))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        // Cashier Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('Journal de Caisse', style: AppText.screenTitle),
                  const SizedBox(height: 2),
                  Text(
                    'Opérateur : ${state.operator.name} • Contrôle & Traçabilité',
                    style: AppText.caption,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.infoTint,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.info),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.badge_outlined,
                    size: 13,
                    color: AppColors.info,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Caissier',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.info,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Cashier Shift Metrics Row
        Row(
          children: <Widget>[
            Expanded(
              child: _CashierKpiCard(
                label: 'Encaissé aujourd\'hui',
                value: formatXaf(totalCashXaf),
                icon: Icons.payments_outlined,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _CashierKpiCard(
                label: 'Tickets émis',
                value: '${cashierSales.length} ventes',
                icon: Icons.receipt_long_outlined,
                color: const Color(0xFF0284C7),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _CashierKpiCard(
          label: 'Total provende vendue au comptoir',
          value: '${totalSoldKg.toStringAsFixed(1)} KG',
          icon: Icons.scale_outlined,
          color: const Color(0xFF059669),
        ),
        const SizedBox(height: AppSpacing.xl),

        // -------------------------------------------------------------------
        // SECTION 1: Audit des Entrées de Stock & Actions du Gérant
        // Allows cashier to audit incoming stock declared by Admin to prevent
        // phantom inventory or incorrect incoming quantities.
        // -------------------------------------------------------------------
        Row(
          children: <Widget>[
            const Expanded(
              child: Text(
                'Audit des entrées de stock & Gérant',
                style: AppText.itemTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.primaryTintStrong),
              ),
              child: Text(
                '${adminOperations.length} opération${adminOperations.length > 1 ? 's' : ''}',
                style: AppText.captionSmall.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        const Text(
          'Suivi des réapprovisionnements et modifications enregistrés par la gérance pour vérification physique à la réception',
          style: AppText.captionSmall,
        ),
        const SizedBox(height: AppSpacing.sm),

        if (adminOperations.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.cardBorder,
              border: Border.all(color: AppColors.border),
            ),
            child: const Center(
              child: Text(
                'Aucun réapprovisionnement ou mouvement gérant récent.',
                style: AppText.caption,
              ),
            ),
          )
        else
          for (final AuditEntry entry in adminOperations)
            _AdminAuditRow(entry: entry),

        const SizedBox(height: AppSpacing.xl),

        // -------------------------------------------------------------------
        // SECTION 2: Mes Ventes Récentes (Caissier)
        // -------------------------------------------------------------------
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Mes ventes au comptoir (${cashierSales.length})',
                style: AppText.itemTitle,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        const Text(
          'Historique des tickets encaissés durant votre session',
          style: AppText.captionSmall,
        ),
        const SizedBox(height: AppSpacing.sm),

        if (cashierSales.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.cardBorder,
              border: Border.all(color: AppColors.border),
            ),
            child: const Center(
              child: Text(
                'Aucune vente enregistrée pour le moment.',
                style: AppText.caption,
              ),
            ),
          )
        else
          for (final AuditEntry entry in cashierSales)
            Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.xs),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.controlBorder,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          entry.action,
                          style: AppText.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          formatClockTime(entry.timestamp),
                          style: AppText.captionSmall.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (entry.totalXaf != null)
                    Text(
                      formatXaf(entry.totalXaf!),
                      style: AppText.total.copyWith(
                        fontSize: 14,
                        color: AppColors.primary,
                      ),
                    ),
                ],
              ),
            ),
      ],
    );
  }
}

/// An audit entry representing a manager action (stock in, price override, shift closure)
class _AdminAuditRow extends StatelessWidget {
  const _AdminAuditRow({required this.entry});

  final AuditEntry entry;

  @override
  Widget build(BuildContext context) {
    final bool isStockIn = entry.type == AuditActionType.stockAdd;
    final bool isPriceOverride = entry.type == AuditActionType.priceOverride;

    final IconData icon = isStockIn
        ? Icons.inventory_2_outlined
        : (isPriceOverride
            ? Icons.price_change_outlined
            : Icons.admin_panel_settings_outlined);

    final Color badgeColor = isStockIn
        ? AppColors.primary
        : (isPriceOverride ? const Color(0xFFD97706) : const Color(0xFF475569));

    final String badgeLabel = isStockIn
        ? 'ENTRÉE STOCK'
        : (isPriceOverride ? 'TARIF MODIFIÉ' : 'GÉRANCE');

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.controlBorder,
        border: Border.all(
          color: isStockIn
              ? AppColors.primary.withValues(alpha: 0.25)
              : AppColors.border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 16, color: badgeColor),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        badgeLabel,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: badgeColor,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'Par ${entry.userName} • ${formatClockTime(entry.timestamp)}',
                        style: AppText.captionSmall.copyWith(
                          color: AppColors.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  entry.action,
                  style: AppText.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (entry.totalXaf != null)
            Text(
              formatXaf(entry.totalXaf!),
              style: AppText.figure.copyWith(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
        ],
      ),
    );
  }
}

class _CashierKpiCard extends StatelessWidget {
  const _CashierKpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 16, color: color),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  label,
                  style: AppText.captionSmall.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: AppText.total.copyWith(
              fontSize: 18,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
