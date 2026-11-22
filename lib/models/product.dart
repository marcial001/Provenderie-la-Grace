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

  /// Effective image path or URL.
  /// Automatically resolves bundled high-quality local assets for catalog items,
  /// replacing legacy Unsplash links or empty fields.
  String get effectiveImageUrl {
    if (imageUrl.startsWith('assets/')) {
      return imageUrl;
    }
    final String c = code.toUpperCase();
    final String n = name.toLowerCase();
    if (c == 'MAIS-01' || n.contains('maïs') || n.contains('mais')) {
      return 'assets/images/products/mais.jpg';
    }
    if (c == 'SOJA-02' || n.contains('soja')) {
      return 'assets/images/products/soja.jpg';
    }
    if (c == 'CONC-03' || n.contains('conc')) {
      return 'assets/images/products/Concentre.jpg';
    }
    if (c == 'ARRA-04' || n.contains('arachide') || n.contains('arrachide')) {
      return 'assets/images/products/Arachide.jpg';
    }
    if (c == 'PALM-05' || n.contains('palmiste')) {
      return 'assets/images/products/palmiste.jpg';
    }
    if (c == 'SON-06' || n.contains('son')) {
      return 'assets/images/products/son.jpg';
    }
    if (c == 'PREM-09' || n.contains('premix') || n.contains('prémix')) {
      return 'assets/images/products/premix.jpg';
    }
    if (c == 'COQ-07' || n.contains('coquell') || n.contains('coquill')) {
      return 'assets/images/products/coquelle.jpg';
    }
    return imageUrl;
  }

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
    String imgUrl = map['image_url'] as String? ?? '';
    if (imgUrl.isEmpty || imgUrl.contains('unsplash.com')) {
      final String c = (map['code'] as String? ?? '').toUpperCase();
      final String n = (map['name'] as String? ?? '').toLowerCase();
      if (c == 'MAIS-01' || n.contains('maïs') || n.contains('mais')) {
        imgUrl = 'assets/images/products/mais.jpg';
      } else if (c == 'SOJA-02' || n.contains('soja')) {
        imgUrl = 'assets/images/products/soja.jpg';
      } else if (c == 'CONC-03' || n.contains('conc')) {
        imgUrl = 'assets/images/products/Concentre.jpg';
      } else if (c == 'ARRA-04' || n.contains('arachide') || n.contains('arrachide')) {
        imgUrl = 'assets/images/products/Arachide.jpg';
      } else if (c == 'PALM-05' || n.contains('palmiste')) {
        imgUrl = 'assets/images/products/palmiste.jpg';
      } else if (c == 'SON-06' || n.contains('son')) {
        imgUrl = 'assets/images/products/son.jpg';
      } else if (c == 'PREM-09' || n.contains('premix') || n.contains('prémix')) {
        imgUrl = 'assets/images/products/premix.jpg';
      } else if (c == 'COQ-07' || n.contains('coquell') || n.contains('coquill')) {
        imgUrl = 'assets/images/products/coquelle.jpg';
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
      imageUrl: imgUrl,
      description: map['description'] as String?,
      composition: map['composition'] as String?,
      instructions: map['instructions'] as String?,
    );
  }
}
