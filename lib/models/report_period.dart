/// Date-range tabs available on the Reports screen.
enum ReportPeriod {
  daily('Daily'),
  weekly('Weekly'),
  monthly('Monthly'),
  yearly('Yearly');

  const ReportPeriod(this.label);

  /// Label shown on the tab.
  final String label;
}
