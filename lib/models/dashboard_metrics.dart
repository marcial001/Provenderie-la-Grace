/// Aggregated figures shown on the Home dashboard cards.
///
/// Each card in the wireframe pairs a headline figure with a secondary caption
/// ("+12% vs yesterday", "8 active references", "22% average margin"), so those
/// captions travel with the numbers.
class DashboardMetrics {
  const DashboardMetrics({
    required this.salesTodayXaf,
    required this.salesDeltaPercent,
    required this.totalStockKg,
    required this.activeReferences,
    required this.criticalCount,
    required this.profitTodayXaf,
    required this.averageMarginPercent,
  });

  /// Total value of sales recorded today, in XAF.
  final int salesTodayXaf;

  /// Percentage change in sales against the same point yesterday.
  final int salesDeltaPercent;

  /// Total quantity of feed currently in stock, in kilograms.
  final double totalStockKg;

  /// How many distinct products are held, i.e. active references.
  final int activeReferences;

  /// Number of products at or below their minimum stock threshold.
  final int criticalCount;

  /// Estimated profit for today, in XAF.
  final int profitTodayXaf;

  /// Blended margin across today's sales, as a percentage.
  final int averageMarginPercent;
}
