import 'product.dart';

/// A single line in the point-of-sale cart.
///
/// The unit price starts at the product's default and may be overridden by the
/// cashier for a specific transaction — the wireframe exposes exactly this with
/// its editable "X XAF/KG" control on every cart row.
class CartLine {
  const CartLine({
    required this.product,
    required this.quantityKg,
    required this.unitPriceXaf,
  });

  /// Creates a line from a product, applying its default unit price.
  factory CartLine.fromProduct(Product product, {double quantityKg = 25}) {
    return CartLine(
      product: product,
      quantityKg: quantityKg,
      unitPriceXaf: product.pricePerKgXaf,
    );
  }

  final Product product;

  /// Quantity selected for this transaction, in kilograms.
  final double quantityKg;

  /// Unit price per kilogram actually applied (default or overridden), in XAF.
  final int unitPriceXaf;

  /// Line total in XAF, rounded to whole francs.
  int get totalXaf => (quantityKg * unitPriceXaf).round();

  /// True when the cashier overrode the product's default price.
  bool get hasCustomPrice => unitPriceXaf != product.pricePerKgXaf;

  CartLine copyWith({double? quantityKg, int? unitPriceXaf}) {
    return CartLine(
      product: product,
      quantityKg: quantityKg ?? this.quantityKg,
      unitPriceXaf: unitPriceXaf ?? this.unitPriceXaf,
    );
  }
}
