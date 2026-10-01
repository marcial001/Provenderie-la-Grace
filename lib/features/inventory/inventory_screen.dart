import 'package:flutter/material.dart';

import '../../components/section_header.dart';
import '../../data/mock_data.dart';
import '../../models/product.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/currency.dart';
import 'widgets/category_filter_chips.dart';
import 'widgets/inventory_search_bar.dart';
import 'widgets/product_card.dart';

/// Screen 2 — Inventory & Stock Management.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key, this.products = MockData.products});

  final List<Product> products;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  ProductCategory? _category;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> get _visibleProducts {
    final String query = _query.trim().toLowerCase();
    return widget.products.where((Product product) {
      final bool matchesCategory =
          _category == null || product.category == _category;
      final bool matchesQuery =
          query.isEmpty || product.name.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  double get _totalStockKg => _visibleProducts.fold<double>(
        0,
        (double sum, Product product) => sum + product.stockKg,
      );

  @override
  Widget build(BuildContext context) {
    final List<Product> products = _visibleProducts;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('Inventory & Stock', style: AppText.screenTitle),
                const SizedBox(height: 2),
                Text(
                  '${products.length} products · ${formatKg(_totalStockKg)} in stock',
                  style: AppText.caption,
                ),
                const SizedBox(height: AppSpacing.lg),
                InventorySearchBar(
                  controller: _searchController,
                  onChanged: (String value) => setState(() => _query = value),
                ),
                const SizedBox(height: AppSpacing.md),
                CategoryFilterChips(
                  selected: _category,
                  onSelect: (ProductCategory? category) =>
                      setState(() => _category = category),
                ),
              ],
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? const _EmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xs,
                      AppSpacing.lg,
                      AppSpacing.navBarOverhang + AppSpacing.xxl,
                    ),
                    itemCount: products.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (BuildContext context, int index) =>
                        ProductCard(product: products[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Shown when the search/filter combination matches nothing.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.search_off, size: 42, color: AppColors.textMuted),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No products match your search',
              textAlign: TextAlign.center,
              style: AppText.bodyStrong.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
