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

  /// Tonnage sold, in kilograms. Only sales carry it, so the day's sold weight
  /// can be summed from the log rather than restated on each screen.
  final double? quantityKg;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'user_name': userName,
        'action': action,
        'type': type.name,
        'total_xaf': totalXaf,
        'quantity_kg': quantityKg,
      };

  factory AuditEntry.fromMap(Map<String, dynamic> map) {
    AuditActionType actionType = AuditActionType.sale;
    final String typeStr = map['type'] as String? ?? '';
    for (final AuditActionType t in AuditActionType.values) {
      if (t.name == typeStr || t.label == typeStr) {
        actionType = t;
        break;
      }
    }
    return AuditEntry(
      id: map['id'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
      userName: map['user_name'] as String,
      action: map['action'] as String,
      type: actionType,
      totalXaf: (map['total_xaf'] as num?)?.toInt(),
      quantityKg: (map['quantity_kg'] as num?)?.toDouble(),
    );
  }
}
