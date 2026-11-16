import 'dart:io';

import 'package:flutter/material.dart';

import '../../components/section_heading.dart';
import '../../data/mock_data.dart';
import '../../models/app_toast.dart';
import '../../models/audit_entry.dart';
import '../../models/cash_shift.dart';
import '../../models/report_metric.dart';
import '../../models/report_period.dart';
import '../../models/revenue_point.dart';
import '../../services/report_export_service.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/currency.dart';
import '../../utils/date_format.dart';
import '../profile/widgets/cash_shift_closure_dialog.dart';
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

  Future<void> _export(String format) async {
    final AppState state = AppStateScope.of(context);
    try {
      final CashShift? latestShift =
          state.cashShifts.isNotEmpty ? state.cashShifts.first : null;
      if (format.contains('Excel') || format.contains('xlsx') || format.contains('CSV')) {
        final File file = await ReportExportService.generateZReportCsv(
          state: state,
          shift: latestShift,
        );
        if (mounted) {
          _showExportSuccessDialog(
            context,
            title: 'Export Excel (CSV) Réussi',
            file: file,
            description:
                'Le rapport complet avec l\'état des stocks, le journal de caisse et la traçabilité a été exporté.',
          );
        }
      } else {
        final File file = await ReportExportService.generateZReportTextTicket(
          state: state,
          shift: latestShift,
        );
        if (mounted) {
          _showExportSuccessDialog(
            context,
            title: 'Export Rapport Z Réussi',
            file: file,
            description:
                'Le ticket officiel de réconciliation et de clôture journalière a été généré.',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        state.showToast('Erreur d\'export : $e', kind: ToastKind.alert);
      }
    }
  }

  void _showExportSuccessDialog(
    BuildContext context, {
    required String title,
    required File file,
    required String description,
  }) {
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: Row(
          children: <Widget>[
            const Icon(Icons.check_circle, color: AppColors.primary, size: 22),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(description, style: AppText.caption),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Fichier : ${file.path.split(Platform.pathSeparator).last}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Emplacement : ${file.path}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _showZReportDetailsDialog(BuildContext context, CashShift shift) {
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        title: Row(
          children: <Widget>[
            const Icon(Icons.receipt_long, color: AppColors.primary, size: 22),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                'Détail ${shift.shiftNumber}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _ZReportDetailRow(label: 'Caissier', value: shift.cashierName),
            _ZReportDetailRow(
              label: 'Heure de clôture',
              value:
                  '${shift.closedAt?.hour.toString().padLeft(2, '0')}:${shift.closedAt?.minute.toString().padLeft(2, '0')}',
            ),
            _ZReportDetailRow(
              label: 'Nombre de ventes',
              value: '${shift.totalSalesCount} transactions',
            ),
            const Divider(height: 16),
            _ZReportDetailRow(
              label: 'Ventes espèces',
              value: formatXaf(shift.totalSalesXaf),
              bold: true,
            ),
            _ZReportDetailRow(
              label: 'Fond initial',
              value: formatXaf(shift.openingFloatXaf),
            ),
            _ZReportDetailRow(
              label: 'Total attendu',
              value: formatXaf(shift.expectedCashXaf),
              bold: true,
            ),
            _ZReportDetailRow(
              label: 'Espèces comptées',
              value: formatXaf(shift.countedCashXaf),
              bold: true,
            ),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                const Expanded(
                  child: Text(
                    'Écart de caisse :',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                _ShiftStatusBadge(
                  status: shift.status,
                  discrepancyXaf: shift.discrepancyXaf,
                ),
              ],
            ),
            if (shift.notes != null && shift.notes!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                'Note : ${shift.notes!}',
                style: const TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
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
        _ZReportsSection(
          shifts: state.cashShifts,
          onViewShift: (CashShift shift) =>
              _showZReportDetailsDialog(context, shift),
          onSimulateShift: () {
            CashShiftClosureDialog.show(
              context: context,
              theoreticalSalesXaf: state.metrics.salesTodayXaf,
            );
          },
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
        const SizedBox(height: AppSpacing.md),
        _CashierShiftClosureActionCard(
          totalCashXaf: totalCashXaf,
          onTap: () {
            CashShiftClosureDialog.show(
              context: context,
              theoreticalSalesXaf: totalCashXaf,
            );
          },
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

class _ZReportsSection extends StatelessWidget {
  const _ZReportsSection({
    required this.shifts,
    required this.onViewShift,
    required this.onSimulateShift,
  });

  final List<CashShift> shifts;
  final ValueChanged<CashShift> onViewShift;
  final VoidCallback onSimulateShift;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeading(
          title: 'Rapports Z & Clôtures',
          padding: EdgeInsets.zero,
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: AppColors.primaryTintStrong),
            ),
            child: Text(
              '${shifts.length} clôture${shifts.length > 1 ? 's' : ''}',
              style: AppText.captionSmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (shifts.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.cardBorder,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: <Widget>[
                const Icon(
                  Icons.receipt_long_outlined,
                  size: 32,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'Aucun Rapport Z archivé pour le moment',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Les réconciliations de caisse effectuées par les caissiers apparaîtront ici.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: onSimulateShift,
                  icon: const Icon(Icons.point_of_sale, size: 14),
                  label: const Text('Effectuer une clôture de caisse'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.controlBorder,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...shifts.map((CashShift s) => _ZReportCard(
                shift: s,
                onTap: () => onViewShift(s),
              )),
      ],
    );
  }
}

class _ZReportCard extends StatelessWidget {
  const _ZReportCard({
    required this.shift,
    required this.onTap,
  });

  final CashShift shift;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Row(
                  children: <Widget>[
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        shift.shiftNumber,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        'Par ${shift.cashierName}',
                        style: AppText.captionSmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              _ShiftStatusBadge(
                status: shift.status,
                discrepancyXaf: shift.discrepancyXaf,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Text(
                  'Ventes: ${formatXaf(shift.totalSalesXaf)} (${shift.totalSalesCount} ventes)',
                  style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'Déclaré: ${formatXaf(shift.countedCashXaf)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const <Widget>[
                    Text(
                      'Voir le détail',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(Icons.chevron_right, size: 14, color: AppColors.primary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CashierShiftClosureActionCard extends StatelessWidget {
  const _CashierShiftClosureActionCard({
    required this.totalCashXaf,
    required this.onTap,
  });

  final int totalCashXaf;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.point_of_sale,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Fin de Relève & Clôture',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Comptage aveugle des espèces et Rapport Z',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onTap,
              icon: const Icon(Icons.lock_clock_outlined, size: 16),
              label: const Text('Clôturer la caisse'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.controlBorder,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ZReportDetailRow extends StatelessWidget {
  const _ZReportDetailRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: bold ? AppColors.textPrimary : AppColors.textMuted,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: bold ? AppColors.textPrimary : AppColors.textSecondary,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ShiftStatusBadge extends StatelessWidget {
  const _ShiftStatusBadge({
    required this.status,
    required this.discrepancyXaf,
  });

  final ShiftStatus status;
  final int discrepancyXaf;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Color border;
    String label;

    switch (status) {
      case ShiftStatus.balanced:
        bg = const Color(0xFFECFDF5);
        fg = const Color(0xFF047857);
        border = const Color(0xFFA7F3D0);
        label = 'Équilibrée';
        break;
      case ShiftStatus.surplus:
        bg = const Color(0xFFEFF6FF);
        fg = const Color(0xFF1D4ED8);
        border = const Color(0xFFBFDBFE);
        label = '+$discrepancyXaf XAF';
        break;
      case ShiftStatus.shortage:
        bg = const Color(0xFFFEF2F2);
        fg = AppColors.alert;
        border = const Color(0xFFFECACA);
        label = '$discrepancyXaf XAF';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

