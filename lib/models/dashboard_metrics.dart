/// Aggregated figures shown on the Home dashboard cards.
class DashboardMetrics {
  const DashboardMetrics({
    required this.salesTodayXaf,
    required this.totalStockKg,
    required this.lowStockCount,
    required this.profitTodayXaf,
  });

  /// Total value of sales recorded today, in XAF.
  final int salesTodayXaf;

  /// Total quantity of feed currently in stock, in kilograms.
  final double totalStockKg;

  /// Number of products below the minimum stock threshold.
  final int lowStockCount;

  /// Estimated profit for today, in XAF.
  final int profitTodayXaf;
}
