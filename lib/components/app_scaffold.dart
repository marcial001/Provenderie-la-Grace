import 'package:flutter/material.dart';

import '../features/home/home_screen.dart';
import '../features/inventory/inventory_screen.dart';
import '../features/modals/modals_container.dart';
import '../features/profile/profile_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/stock/stock_screen.dart';
import '../navigation/app_section.dart';
import '../state/app_state.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_header.dart';
import 'bottom_nav_bar.dart';
import 'floating_cart_button.dart';
import 'toast_banner.dart';

/// The single shell that hosts every screen.
///
/// Keeps the green header, the toast overlay, the bottom navigation bar,
/// and the Floating Cart Button in place while the body swaps between sections.
class AppScaffold extends StatelessWidget {
  const AppScaffold({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: const FloatingCartButton(),
      bottomNavigationBar: const BottomNavBar(),
      body: Stack(
        children: <Widget>[
          Column(
            children: <Widget>[
              const AppHeader(),
              Expanded(child: _bodyFor(state.section)),
            ],
          ),
          if (state.toast != null)
            Positioned(
              top: AppSpacing.navBarHeight,
              left: AppSpacing.md,
              right: AppSpacing.md,
              child: ToastBanner(
                message: state.toast!,
                onClose: state.dismissToast,
              ),
            ),
          const ModalsContainer(),
        ],
      ),
    );
  }

  Widget _bodyFor(AppSection section) {
    switch (section) {
      case AppSection.home:
        return const HomeScreen();
      case AppSection.inventory:
        return const InventoryScreen();
      case AppSection.stock:
        return const StockScreen();
      case AppSection.reports:
        return const ReportsScreen();
      case AppSection.profile:
        return const ProfileScreen();
    }
  }
}
