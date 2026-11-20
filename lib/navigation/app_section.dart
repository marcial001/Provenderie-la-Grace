import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';

/// The five top-level destinations reachable from the bottom navigation bar.
enum AppSection {
  home('Home', Icons.home_outlined, Icons.home),
  inventory('Products', Icons.grid_view_outlined, Icons.grid_view),
  stock('Stock', Icons.warehouse_outlined, Icons.warehouse),
  reports('Reports', Icons.bar_chart_outlined, Icons.bar_chart),
  profile('Profile', Icons.person_outline, Icons.person);

  const AppSection(this.label, this.icon, this.activeIcon);

  /// Short text label shown under the icon.
  final String label;

  /// Icon shown when this destination is not selected.
  final IconData icon;

  /// Icon shown when this destination is selected.
  final IconData activeIcon;

  /// Returns localized label matching user's active language.
  String localizedLabel(AppLocalizations l10n) {
    switch (this) {
      case AppSection.home:
        return l10n.navHome;
      case AppSection.inventory:
        return l10n.navProducts;
      case AppSection.stock:
        return l10n.navStock;
      case AppSection.reports:
        return l10n.navReports;
      case AppSection.profile:
        return l10n.navProfile;
    }
  }
}
