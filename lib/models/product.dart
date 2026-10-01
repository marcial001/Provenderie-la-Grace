import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Stock level (in KG) at or below which a product is considered low/critical.
const double kLowStockThresholdKg = 50;

/// Product categories used by the inventory filter chips.
enum ProductCategory {
  poultryFeed('Poultry Feed'),
  cattleFeed('Cattle Feed'),
  concentrates('Concentrates');

  const ProductCategory(this.label);

  /// English label shown in the UI, matching the client brief.
  final String label;
}

/// A feed product held in stock and sold by the kilogram.
@immutable
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.stockKg,
    required this.pricePerKgXaf,
  });

  final String id;
  final String name;
  final ProductCategory category;

  /// Remaining stock, expressed in kilograms.
  final double stockKg;

  /// Default selling price for one kilogram, in XAF.
  final int pricePerKgXaf;

  /// True when stock has fallen below the minimum threshold.
  bool get isLowStock => stockKg < kLowStockThresholdKg;

  /// Short monogram used on the drawn feed-bag thumbnail.
  String get monogram => name.substring(0, 1).toUpperCase();

  /// Accent colour for the product thumbnail, derived from its category.
  Color get accent {
    switch (category) {
      case ProductCategory.poultryFeed:
        return AppColors.accent;
      case ProductCategory.cattleFeed:
        return AppColors.primary;
      case ProductCategory.concentrates:
        return const Color(0xFF0E7490);
    }
  }
}
