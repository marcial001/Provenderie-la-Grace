/// A single bar in the revenue chart on the Reports screen.
class RevenuePoint {
  const RevenuePoint({required this.label, required this.amountXaf});

  /// Axis label, e.g. "Mon", "Wk 1", "Jan".
  final String label;

  /// Revenue for this point, in XAF.
  final int amountXaf;
}
