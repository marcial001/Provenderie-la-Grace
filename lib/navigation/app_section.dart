import 'package:flutter/material.dart';

/// The five top-level destinations reachable from the bottom navigation bar.
///
/// The wireframe's bar is flat — five equal items, no raised centre button —
/// with the labels Accueil / Stocks / Caisse / Rapports / Profil. The app keeps
/// English copy, so the same five destinations read Home, Inventory, POS,
/// Reports and Profile. The POS item carries the live cart-count badge.
enum AppSection {
  home('Home', Icons.home_outlined, Icons.home),
  inventory('Inventory', Icons.inventory_2_outlined, Icons.inventory_2),
  pos('POS', Icons.shopping_cart_outlined, Icons.shopping_cart),
  reports('Reports', Icons.bar_chart_outlined, Icons.bar_chart),
  profile('Profile', Icons.person_outline, Icons.person);

  const AppSection(this.label, this.icon, this.activeIcon);

  /// Short text label shown under the icon.
  final String label;

  /// Icon shown when this destination is not selected.
  final IconData icon;

  /// Icon shown when this destination is selected.
  final IconData activeIcon;
}
