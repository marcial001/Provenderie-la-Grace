import 'package:flutter/material.dart';

import '../../components/section_header.dart';
import '../../data/mock_data.dart';
import '../../models/report_period.dart';
import '../../models/revenue_point.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import 'widgets/audit_log_list.dart';
import 'widgets/export_buttons.dart';
import 'widgets/period_tabs.dart';
import 'widgets/report_summary_card.dart';
import 'widgets/revenue_bar_chart.dart';

/// Screen 4 — Sales Reporting & Export.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  ReportPeriod _period = ReportPeriod.daily;

  List<RevenuePoint> get _points =>
      MockData.revenue[_period] ?? const <RevenuePoint>[];

  int get _totalXaf {
    int total = 0;
    for (final RevenuePoint point in _points) {
      total += point.amountXaf;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.navBarOverhang + AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Reports', style: AppText.screenTitle),
            const SizedBox(height: 2),
            Text('Sales reporting & export', style: AppText.caption),
            const SizedBox(height: AppSpacing.xl),
            PeriodTabs(
              selected: _period,
              onSelect: (ReportPeriod period) =>
                  setState(() => _period = period),
            ),
            const SizedBox(height: AppSpacing.xl),
            RevenueBarChart(points: _points),
            const SizedBox(height: AppSpacing.xl),
            ReportSummaryCard(
              periodLabel: _period.label,
              totalXaf: _totalXaf,
              transactionCount: 128,
              topProductName: 'Aliment Pondeuse Phase 1',
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: 'Export'),
            ExportButtons(
              onExportPdf: () => _showExportMessage('PDF report'),
              onExportExcel: () => _showExportMessage('Excel workbook'),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: 'Audit Log'),
            AuditLogList(entries: MockData.auditLog),
          ],
        ),
      ),
    );
  }

  void _showExportMessage(String what) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$what for ${_period.label} ready to export')),
    );
  }
}
