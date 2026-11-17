import 'package:flutter/material.dart';

import '../../components/critical_stock_banner.dart';
import '../../components/section_heading.dart';
import '../../models/audit_entry.dart';
import '../../models/product.dart';
import '../../navigation/app_section.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_spacing.dart';
import '../modals/manager_pin_dialog.dart';
import 'widgets/hero_carousel.dart';
import 'widgets/metrics_grid.dart';
import 'widgets/quick_actions_row.dart';
import 'widgets/stock_preview_card.dart';

/// Home — dashboard and stock overview.
///
/// The wireframe's `DashboardScreen`: a 2 × 2 metrics grid, the red critical
/// stock banner, the three quick actions and a short stock preview. Every figure
/// comes from [AppState], so the screen reacts immediately to sales and stock
/// movements made elsewhere in the app.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// How many references the preview card lists.
  static const int previewCount = 4;

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final List<Product> critical = state.criticalProducts;
    final List<Product> preview =
        state.products.take(previewCount).toList();

    final int salesCount = state.auditLog
        .where((AuditEntry e) => e.type == AuditActionType.sale)
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        const HeroCarousel(),
        const SizedBox(height: AppSpacing.lg),
        MetricsGrid(
          metrics: state.metrics,
          isCashier: state.isCashier,
          salesCount: salesCount,
          isSalesVisible: state.isSalesVisible,
          onToggleSalesVisibility: state.toggleSalesVisibility,
          onCriticalTap: () => state.selectSection(AppSection.inventory),
        ),
        if (critical.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          CriticalStockBanner(
            products: critical,
            onRestock: () => state.selectSection(AppSection.inventory),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        const SectionHeading(title: 'Actions rapides'),
        const SizedBox(height: AppSpacing.sm),
        QuickActionsRow(
          onNewSale: () => state.selectSection(AppSection.inventory),
          onAddStock: () {
            if (state.isCashier) {
              ManagerPinDialog.show(
                context: context,
                title: 'Autorisation Gérant',
                reason:
                    'Le réapprovisionnement de stock nécessite le code PIN Gérant.',
                onAuthorized: state.openAddStock,
              );
            } else {
              state.openAddStock();
            }
          },
          onGenerateReport: () => state.selectSection(AppSection.reports),
        ),
        const SizedBox(height: AppSpacing.xl),
        StockPreviewCard(
          products: preview,
          totalCount: state.products.length,
          onSeeAll: () => state.selectSection(AppSection.inventory),
        ),
      ],
    );
  }
}
