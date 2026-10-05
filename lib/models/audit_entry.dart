/// The kind of operation recorded in the audit log.
///
/// Traceability is a hard requirement in the technical note, so every mutation
/// the app performs writes one of these entries.
enum AuditActionType {
  sale('Sale'),
  stockAdd('Stock in'),
  priceOverride('Price override'),
  export('Export');

  const AuditActionType(this.label);

  /// Short English label, used for the log row marker.
  final String label;
}

/// A single immutable record in the operations audit log.
class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.timestamp,
    required this.userName,
    required this.action,
    required this.type,
    this.totalXaf,
    this.quantityKg,
  });

  final String id;

  final DateTime timestamp;

  /// Name of the operator who performed the action.
  final String userName;

  /// Short description, e.g. "Sale POS #4892 (250 KG Pondeuse)".
  final String action;

  /// What kind of operation this was.
  final AuditActionType type;

  /// Amount involved, in XAF. Null for pure stock movements and exports.
  final int? totalXaf;

  /// Weight the operation moved, in kilograms. Set for sales (the tonnage sold)
  /// and for stock movements, so day totals can be summed from the log instead
  /// of being restated on each screen.
  final double? quantityKg;
}
