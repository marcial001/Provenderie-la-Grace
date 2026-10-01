import 'package:flutter/material.dart';

import '../../components/section_header.dart';
import '../../data/mock_data.dart';
import '../../models/dashboard_metrics.dart';
import '../../models/operator_profile.dart';
import '../../models/product.dart';
import '../../navigation/app_section.dart';
import '../../theme/app_spacing.dart';
import 'widgets/home_header.dart';
import 'widgets/low_stock_alerts.dart';
import 'widgets/metrics_grid.dart';
import 'widgets/quick_actions.dart';

/// Screen 1 — Dashboard & Stock Overview.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onNavigate,
    this.operator = MockData.operator,
    this.metrics,
    this.today,
  });

  /// Requests navigation to another top-level section.
  final ValueChanged<AppSection> onNavigate;

  final OperatorProfile operator;
  final DashboardMetrics? metrics;
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final DashboardMetrics figures = metrics ?? MockData.metrics;
    final DateTime date = today ?? DateTime.now();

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
            HomeHeader(operator: operator, date: date),
            const SizedBox(height: AppSpacing.xxl),
            MetricsGrid(metrics: figures),
            const SizedBox(height: AppSpacing.xxl),
            LowStockAlerts(products: MockData.lowStockProducts),
            const SizedBox(height: AppSpacing.xxl),
            const SectionHeader(title: 'Quick Actions'),
            QuickActions(
              onNewSale: () => onNavigate(AppSection.sale),
              onAddStock: () => onNavigate(AppSection.inventory),
              onGenerateReport: () => onNavigate(AppSection.reports),
            ),
          ],
        ),
      ),
    );
  }
}
