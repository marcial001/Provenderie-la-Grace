import 'package:flutter/material.dart';

/// The five top-level destinations reachable from the bottom navigation bar.
///
/// Order matches the bar from left to right: Home, Inventory, New Sale (centre),
/// Reports, Profile.
enum AppSection {
  home('Home', Icons.home_outlined, Icons.home),
  inventory('Inventory', Icons.inventory_2_outlined, Icons.inventory_2),
  sale('New Sale', Icons.add, Icons.add),
  reports('Reports', Icons.bar_chart, Icons.bar_chart),
  profile('Profile', Icons.person_outline, Icons.person);

  const AppSection(this.label, this.icon, this.activeIcon);

  /// Short text label shown under the icon.
  final String label;

  /// Icon shown when this destination is not selected.
  final IconData icon;

  /// Icon shown when this destination is selected.
  final IconData activeIcon;

  /// True for the enlarged, raised centre destination.
  bool get isCentre => this == AppSection.sale;
}
