import 'package:flutter/material.dart';

import '../../components/section_heading.dart';
import '../../data/mock_data.dart';
import '../../models/app_toast.dart';
import '../../models/report_metric.dart';
import '../../models/report_period.dart';
import '../../models/revenue_point.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_spacing.dart';
import 'widgets/audit_log_list.dart';
import 'widgets/export_buttons.dart';
import 'widgets/period_tabs.dart';
import 'widgets/report_kpi_row.dart';
import 'widgets/revenue_bar_chart.dart';

/// Reports — sales analysis and the audit trail.
///
/// The wireframe's `ReportsScreen`: period tabs, a swappable Sales / Quantity
/// chart, KPI figures, the two export actions and the audit log. Series data
/// comes from [MockData] until the reporting layer is connected; the audit log,
/// in contrast, is live [AppState] data, so sales made on the POS screen appear
/// here immediately.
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
}
