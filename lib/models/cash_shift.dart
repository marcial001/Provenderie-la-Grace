import 'package:flutter/foundation.dart';

/// Status of the cash drawer reconciliation.
enum ShiftStatus {
  balanced('Équilibrée'),
  surplus('Excédent'),
  shortage('Déficit');

  const ShiftStatus(this.label);
  final String label;
}

/// A formal cashier shift closure (Clôture de Caisse / Rapport Z)
/// recording declared physical cash versus expected sales takings.
@immutable
class CashShift {
  const CashShift({
    required this.id,
    required this.shiftNumber,
    required this.cashierName,
    required this.openedAt,
    this.closedAt,
    required this.openingFloatXaf,
    required this.totalSalesCount,
    required this.totalSalesXaf,
    required this.expectedCashXaf,
    required this.countedCashXaf,
    required this.discrepancyXaf,
    this.notes,
    this.isClosed = true,
  });

  final String id;

  /// Identifier code for the Z-report, e.g. "Z-20261116-001".
  final String shiftNumber;

  /// Name of the operator who held the till.
  final String cashierName;

  /// Start timestamp of the till session.
  final DateTime openedAt;

  /// End timestamp when the till was closed.
  final DateTime? closedAt;

  /// Initial float / fond de caisse at shift start (in XAF).
  final int openingFloatXaf;

  /// Number of sales transactions completed during the shift.
  final int totalSalesCount;

  /// Total sum of sales takings (in XAF).
  final int totalSalesXaf;

  /// Expected total cash in drawer (openingFloat + totalSales).
  final int expectedCashXaf;

  /// Physical cash counted by the operator at closing.
  final int countedCashXaf;

  /// Difference between counted cash and expected cash:
  /// counted - expected (0 = balanced, >0 = surplus, <0 = deficit).
  final int discrepancyXaf;

  /// Optional shift closure note or cashier explanation.
  final String? notes;

  /// Whether the shift is fully closed (Z-Report finalised).
  final bool isClosed;

  ShiftStatus get status {
    if (discrepancyXaf == 0) return ShiftStatus.balanced;
    if (discrepancyXaf > 0) return ShiftStatus.surplus;
    return ShiftStatus.shortage;
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'shift_number': shiftNumber,
        'cashier_name': cashierName,
        'opened_at': openedAt.toIso8601String(),
        'closed_at': closedAt?.toIso8601String(),
        'opening_float_xaf': openingFloatXaf,
        'total_sales_count': totalSalesCount,
        'total_sales_xaf': totalSalesXaf,
        'expected_cash_xaf': expectedCashXaf,
        'counted_cash_xaf': countedCashXaf,
        'discrepancy_xaf': discrepancyXaf,
        'notes': notes,
        'is_closed': isClosed ? 1 : 0,
      };

  factory CashShift.fromMap(Map<String, dynamic> map) => CashShift(
        id: map['id'] as String,
        shiftNumber: map['shift_number'] as String,
        cashierName: map['cashier_name'] as String,
        openedAt: DateTime.parse(map['opened_at'] as String),
        closedAt: map['closed_at'] != null
            ? DateTime.parse(map['closed_at'] as String)
            : null,
        openingFloatXaf: (map['opening_float_xaf'] as num?)?.toInt() ?? 0,
        totalSalesCount: (map['total_sales_count'] as num?)?.toInt() ?? 0,
        totalSalesXaf: (map['total_sales_xaf'] as num?)?.toInt() ?? 0,
        expectedCashXaf: (map['expected_cash_xaf'] as num?)?.toInt() ?? 0,
        countedCashXaf: (map['counted_cash_xaf'] as num?)?.toInt() ?? 0,
        discrepancyXaf: (map['discrepancy_xaf'] as num?)?.toInt() ?? 0,
        notes: map['notes'] as String?,
        isClosed: ((map['is_closed'] as num?)?.toInt() ?? 1) == 1,
      );
}
