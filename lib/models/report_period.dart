/// Date-range tabs available on the Reports screen.
enum ReportPeriod {
  daily('Jour'),
  weekly('Semaine'),
  monthly('Mois'),
  yearly('Année');

  const ReportPeriod(this.label);

  /// Label shown on the tab.
  final String label;
}
