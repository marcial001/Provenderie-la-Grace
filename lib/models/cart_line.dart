import 'product.dart';

/// A single line in the point-of-sale cart.
///
/// The unit price starts at the product's default and may be overridden by the
/// cashier for a specific transaction.
class CartLine {
  const CartLine({
    required this.product,
    required this.quantityKg,
    required this.unitPriceXaf,
  });

  /// Creates a line from a product using its default price.
  factory CartLine.fromProduct(Product product, {int quantityKg = 1}) {
    return CartLine(
      product: product,
      quantityKg: quantityKg,
      unitPriceXaf: product.pricePerKgXaf,
    );
  }

  final Product product;

  /// Quantity selected for this transaction, in kilograms.
  final int quantityKg;

  /// Unit price per kilogram actually applied (default or overridden), in XAF.
  final int unitPriceXaf;

  /// Line total in XAF.
  int get totalXaf => quantityKg * unitPriceXaf;

  /// True when the cashier overrode the default price.
  bool get hasCustomPrice => unitPriceXaf != product.pricePerKgXaf;

  CartLine copyWith({int? quantityKg, int? unitPriceXaf}) {
    return CartLine(
      product: product,
      quantityKg: quantityKg ?? this.quantityKg,
      unitPriceXaf: unitPriceXaf ?? this.unitPriceXaf,
    );
  }
}
