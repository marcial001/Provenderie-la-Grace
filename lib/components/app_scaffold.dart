import 'package:flutter/material.dart';

import '../features/home/home_screen.dart';
import '../features/inventory/inventory_screen.dart';
import '../features/pos/pos_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/modals/modals_container.dart';
import '../navigation/app_section.dart';
import '../state/app_state.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_header.dart';
import 'bottom_nav_bar.dart';
import 'toast_banner.dart';

/// The single shell that hosts every screen.
///
/// Keeps the green header, the toast overlay and the flat navigation bar in
/// place while only the body swaps as the operator moves between sections —
/// exactly how the wireframe's root component behaves.
class AppScaffold extends StatelessWidget {
  const AppScaffold({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: <Widget>[
          Column(
            children: <Widget>[
              const AppHeader(),
              Expanded(child: _bodyFor(state.section)),
              const BottomNavBar(),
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
      case AppSection.pos:
        return const PosScreen();
      case AppSection.reports:
        return const ReportsScreen();
      case AppSection.profile:
        return const ProfileScreen();
    }
  }
}
