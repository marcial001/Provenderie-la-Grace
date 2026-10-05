import 'package:flutter/material.dart';

import '../../models/product.dart';
import '../../navigation/app_section.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import 'widgets/category_filter_chips.dart';
import 'widgets/inventory_search_bar.dart';
import 'widgets/product_card.dart';

/// Inventory — stock management.
///
/// Implements the wireframe's `InventoryScreen`: search plus category filters,
/// a result summary, one card per reference, and an empty state. Every card
/// uses the shared critical rule (`stock ≤ minimum threshold`); the wireframe
/// hard-coded "below 50 KG" here while the dashboard used the threshold, and
/// that discrepancy is deliberately resolved in favour of the threshold.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _query = '';
  ProductCategory? _category;

  bool _matches(Product product) {
    final bool matchesCategory =
        _category == null || product.category == _category;
    final String needle = _query.trim().toLowerCase();
    final bool matchesQuery = needle.isEmpty ||
        product.name.toLowerCase().contains(needle) ||
        product.code.toLowerCase().contains(needle);
    return matchesCategory && matchesQuery;
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final List<Product> visible =
        state.products.where(_matches).toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        InventorySearchBar(
          onQueryChanged: (String value) => setState(() => _query = value),
          onCreateProduct: state.openNewProduct,
        ),
        const SizedBox(height: AppSpacing.md),
        CategoryFilterChips(
          selected: _category,
          onSelected: (ProductCategory? value) =>
              setState(() => _category = value),
        ),
        const SizedBox(height: AppSpacing.md),
        _ResultSummary(count: visible.length),
        const SizedBox(height: AppSpacing.sm),
        if (visible.isEmpty)
          const _EmptyState()
        else
          for (final Product product in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ProductCard(
                product: product,
                onRestock: () => state.openAddStock(product.id),
                onSell: () {
                  state.addToCart(product, ProductCard.quickSellKg);
                  state.selectSection(AppSection.pos);
                },
              ),
            ),
      ],
    );
  }
}

/// "N products found" plus the critical-stock legend.
class _ResultSummary extends StatelessWidget {
  const _ResultSummary({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Expanded(
            flex: 2,
            child: Text(
              '$count product${count == 1 ? '' : 's'} found',
              style: AppText.caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.alert,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          // Flexible, not fixed: the legend yields to the count on a narrow
          // handset instead of pushing the row past the screen edge.
          Flexible(
            flex: 3,
            child: Text(
              'Critical: at or below minimum',
              style: AppText.caption.copyWith(
                color: AppColors.alert,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown when the search and filters match nothing.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.search_off,
            size: 28,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('No products found', style: AppText.bodyStrong),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Try another keyword or change the category filter.',
            style: AppText.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
