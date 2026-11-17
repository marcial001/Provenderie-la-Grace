import 'package:flutter/material.dart';

/// Which series the Reports chart is plotting.
///
/// The wireframe lets the operator switch its bars between money and volume
/// ("Ventes" / "Quantite"), so both totals stay readable without needing a
/// second chart underneath.
enum ReportMetric {
  revenue('Ventes', 'FCFA', Icons.payments_outlined),
  volume('Quantité', 'KG', Icons.scale_outlined);

  const ReportMetric(this.label, this.unit, this.icon);

  /// Label shown on the metric toggle.
  final String label;

  /// Unit appended to the plotted figure.
  final String unit;

  /// Icon drawn on the toggle.
  final IconData icon;
}
