import 'package:flutter/foundation.dart';

/// An individual line item in a completed and stored sale.
@immutable
class SaleItemRecord {
  const SaleItemRecord({
    required this.id,
    required this.saleId,
    required this.productId,
    required this.productName,
    required this.quantityKg,
    required this.unitPriceXaf,
    required this.lineTotalXaf,
  });

  final String id;
  final String saleId;
  final String productId;
  final String productName;
  final double quantityKg;
  final int unitPriceXaf;
  final int lineTotalXaf;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'sale_id': saleId,
        'product_id': productId,
        'product_name': productName,
        'quantity_kg': quantityKg,
        'unit_price_xaf': unitPriceXaf,
        'line_total_xaf': lineTotalXaf,
      };

  factory SaleItemRecord.fromMap(Map<String, dynamic> map) => SaleItemRecord(
        id: map['id'] as String,
        saleId: map['sale_id'] as String,
        productId: map['product_id'] as String,
        productName: map['product_name'] as String,
        quantityKg: (map['quantity_kg'] as num).toDouble(),
        unitPriceXaf: (map['unit_price_xaf'] as num).toInt(),
        lineTotalXaf: (map['line_total_xaf'] as num).toInt(),
      );
}

/// A completed cash sales transaction persisted locally in SQLite.
@immutable
class SaleRecord {
  const SaleRecord({
    required this.id,
    required this.receiptNumber,
    required this.cashierName,
    required this.totalAmountXaf,
    required this.cashTenderedXaf,
    required this.changeGivenXaf,
    required this.totalKg,
    required this.itemsCount,
    required this.createdAt,
    this.items = const <SaleItemRecord>[],
  });

  final String id;
  final String receiptNumber;
  final String cashierName;
  final int totalAmountXaf;
  final int cashTenderedXaf;
  final int changeGivenXaf;
  final double totalKg;
  final int itemsCount;
  final DateTime createdAt;
  final List<SaleItemRecord> items;

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'receipt_number': receiptNumber,
        'cashier_name': cashierName,
        'total_amount_xaf': totalAmountXaf,
        'cash_tendered_xaf': cashTenderedXaf,
        'change_given_xaf': changeGivenXaf,
        'total_kg': totalKg,
        'items_count': itemsCount,
        'created_at': createdAt.toIso8601String(),
      };

  factory SaleRecord.fromMap(
    Map<String, dynamic> map, [
    List<SaleItemRecord> items = const <SaleItemRecord>[],
  ]) =>
      SaleRecord(
        id: map['id'] as String,
        receiptNumber: map['receipt_number'] as String,
        cashierName: map['cashier_name'] as String,
        totalAmountXaf: (map['total_amount_xaf'] as num).toInt(),
        cashTenderedXaf: (map['cash_tendered_xaf'] as num?)?.toInt() ?? 0,
        changeGivenXaf: (map['change_given_xaf'] as num?)?.toInt() ?? 0,
        totalKg: (map['total_kg'] as num).toDouble(),
        itemsCount: (map['items_count'] as num?)?.toInt() ?? items.length,
        createdAt: DateTime.parse(map['created_at'] as String),
        items: items,
      );
}
