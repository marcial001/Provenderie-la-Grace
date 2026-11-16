import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Product categories used by the inventory and POS filter chips.
///
/// The five labels match the wireframe exactly. Its POS pill row inconsistently
/// omitted `supplements`; per the review that inconsistency is fixed here, so
/// both screens offer the same complete set.
enum ProductCategory {
  poultryFeed('Volailles'),
  cattleFeed('Bovins'),
  pigFeed('Porcs'),
  concentrates('Concentrés'),
  supplements('Minéraux & Prémix');

  const ProductCategory(this.label);

  /// Label shown in the UI.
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
      '$name est un aliment professionnel de haute qualité conçu pour des performances '
      'optimales en élevage (${category.label}).';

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

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'name': name,
        'category': category.name,
        'stock_kg': stockKg,
        'min_threshold_kg': minThresholdKg,
        'price_per_kg_xaf': pricePerKgXaf,
        'bag_size_kg': bagSizeKg,
        'code': code,
        'image_url': imageUrl,
        'description': description,
        'composition': composition,
        'instructions': instructions,
      };

  factory Product.fromMap(Map<String, dynamic> map) {
    ProductCategory cat = ProductCategory.poultryFeed;
    final String catStr = map['category'] as String? ?? '';
    final String catLower = catStr.toLowerCase();

    if (catLower == 'cereal' || catLower == 'céréales' || catLower == 'mais' || catLower.contains('volaille')) {
      cat = ProductCategory.poultryFeed;
    } else if (catLower == 'protein' || catLower == 'protéines' || catLower == 'soja' || catLower.contains('concentr')) {
      cat = ProductCategory.concentrates;
    } else if (catLower == 'mineral' || catLower == 'minéral' || catLower == 'additive' || catLower.contains('supplem') || catLower.contains('prémix') || catLower.contains('premix')) {
      cat = ProductCategory.supplements;
    } else if (catLower.contains('bovin') || catLower.contains('cattle')) {
      cat = ProductCategory.cattleFeed;
    } else if (catLower.contains('porc') || catLower.contains('pig')) {
      cat = ProductCategory.pigFeed;
    } else {
      for (final ProductCategory c in ProductCategory.values) {
        if (c.name.toLowerCase() == catLower || c.label.toLowerCase() == catLower) {
          cat = c;
          break;
        }
      }
    }
    return Product(
      id: map['id'] as String,
      name: map['name'] as String,
      category: cat,
      stockKg: (map['stock_kg'] as num).toDouble(),
      minThresholdKg: (map['min_threshold_kg'] as num).toDouble(),
      pricePerKgXaf: (map['price_per_kg_xaf'] as num).toInt(),
      bagSizeKg: (map['bag_size_kg'] as num).toInt(),
      code: map['code'] as String? ?? '',
      imageUrl: map['image_url'] as String? ?? '',
      description: map['description'] as String?,
      composition: map['composition'] as String?,
      instructions: map['instructions'] as String?,
    );
  }
}
