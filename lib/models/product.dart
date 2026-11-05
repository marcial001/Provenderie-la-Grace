import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Product categories used by the inventory and POS filter chips.
///
/// The five labels match the wireframe exactly. Its POS pill row inconsistently
/// omitted `supplements`; per the review that inconsistency is fixed here, so
/// both screens offer the same complete set.
enum ProductCategory {
  poultryFeed('Poultry Feed'),
  cattleFeed('Cattle Feed'),
  pigFeed('Pig Feed'),
  concentrates('Concentrates'),
  supplements('Supplements');

  const ProductCategory(this.label);

  /// English label shown in the UI.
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
    required this.minThresholdKg,
    required this.pricePerKgXaf,
    required this.bagSizeKg,
    required this.code,
    required this.imageUrl,
    this.description,
    this.composition,
    this.instructions,
  });

  final String id;
  final String name;
  final ProductCategory category;

  /// Remaining stock, expressed in kilograms.
  final double stockKg;

  /// Stock level at or below which this product is treated as critical.
  final double minThresholdKg;

  /// Default selling price for one kilogram, in XAF.
  final int pricePerKgXaf;

  /// Weight of one bag of this feed, used for the "Bags of N KG" caption.
  final int bagSizeKg;

  /// Internal reference code, e.g. `PCH-001`, shown on the thumbnail.
  final String code;

  /// Remote photograph of the product.
  ///
  /// Rendering falls back to a drawn feed bag when this cannot be loaded, so
  /// the app stays usable offline.
  final String imageUrl;

  /// Detailed product overview and description.
  final String? description;

  /// Nutritional composition and ingredients profile.
  final String? composition;

  /// Recommended feeding dosage and handling instructions.
  final String? instructions;

  /// Returns full description or a default based on product name and category.
  String get fullDescription =>
      description ??
      '$name is a professional livestock feed designed for high performance '
          'and optimal growth in the ${category.label} segment.';

  /// True when stock has reached or fallen below the minimum threshold.
  ///
  /// Both the Dashboard and the Inventory screen use this single rule; the
  /// wireframe hard-coded "below 50 KG" on one screen and the threshold on the
  /// other, which is fixed here.
  bool get isCritical => stockKg <= minThresholdKg;

  /// Short monogram used on the drawn feed-bag fallback.
  String get monogram => name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();

  /// Accent colour for the drawn feed-bag fallback, derived from the category.
  Color get accent {
    switch (category) {
      case ProductCategory.poultryFeed:
        return AppColors.accent;
      case ProductCategory.cattleFeed:
        return AppColors.primary;
      case ProductCategory.pigFeed:
        return const Color(0xFF0E7490);
      case ProductCategory.concentrates:
        return const Color(0xFF7C2D12);
      case ProductCategory.supplements:
        return const Color(0xFF6D28D9);
    }
  }

  Product copyWith({
    String? name,
    ProductCategory? category,
    double? stockKg,
    double? minThresholdKg,
    int? pricePerKgXaf,
    int? bagSizeKg,
    String? code,
    String? imageUrl,
    String? description,
    String? composition,
    String? instructions,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      stockKg: stockKg ?? this.stockKg,
      minThresholdKg: minThresholdKg ?? this.minThresholdKg,
      pricePerKgXaf: pricePerKgXaf ?? this.pricePerKgXaf,
      bagSizeKg: bagSizeKg ?? this.bagSizeKg,
      code: code ?? this.code,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      composition: composition ?? this.composition,
      instructions: instructions ?? this.instructions,
    );
  }
}
