/// A single bar in the revenue chart on the Reports screen.
///
/// The wireframe's series carries both money and volume for every point, and
/// the screen totals both for the selected period.
class RevenuePoint {
  const RevenuePoint({
    required this.label,
    required this.revenueXaf,
    required this.quantityKg,
  });

  /// Axis label, e.g. "08:00", "Mon", "Week 1", "Jan".
  final String label;

  /// Revenue for this point, in XAF.
  final int revenueXaf;

  /// Volume sold in this point, in kilograms.
  final double quantityKg;
}
