/// A single immutable record in the operations audit log.
///
/// Mirrors the traceability requirement from the technical note: every stock or
/// sales operation is recorded with its author, action and timestamp.
class AuditEntry {
  const AuditEntry({
    required this.timestamp,
    required this.userName,
    required this.action,
    required this.totalXaf,
  });

  final DateTime timestamp;

  /// Name of the operator who performed the action.
  final String userName;

  /// Short description, e.g. "Sale · 25 KG Aliment Pondeuse".
  final String action;

  /// Amount involved, in XAF. Zero for pure stock movements.
  final int totalXaf;
}
