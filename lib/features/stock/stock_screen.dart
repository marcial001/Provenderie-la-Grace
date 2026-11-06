import 'package:flutter/material.dart';

import '../../components/feed_thumbnail.dart';
import '../../components/section_heading.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/currency.dart';
import '../modals/manager_pin_dialog.dart';
import '../product_details/product_details_screen.dart';

/// Stock Management Screen — Stock restant en magasin.
///
/// Dedicated store inventory page displaying remaining kilograms, 50kg bag
/// equivalents, total store inventory valuation in FCFA, and quick restock actions.
class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  String _search = '';
  int _filterIndex = 0; // 0: Tous, 1: En stock, 2: Critique

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final List<Product> allProducts = state.products;

    // Aggregate statistics for store inventory
    final double totalKg = state.totalStockKg;
    final int totalBags = (totalKg / 50).floor();
    final int totalValueXaf = allProducts.fold<int>(
      0,
      (int acc, Product p) => acc + (p.stockKg * p.pricePerKgXaf).round(),
    );
    final int criticalCount = state.criticalCount;

    // Filter items based on search and selected filter chip
    final String query = _search.trim().toLowerCase();
    final List<Product> filtered = allProducts.where((Product p) {
      final bool matchesQuery = query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.code.toLowerCase().contains(query);
      if (!matchesQuery) return false;

      switch (_filterIndex) {
        case 1: // En stock (non-critique)
          return !p.isCritical;
        case 2: // Critique
          return p.isCritical;
        default:
          return true;
      }
    }).toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        // Screen Header with Role Indicator
        Row(
          children: <Widget>[
            const Expanded(
              child: Text(
                'Stock restant en magasin',
                style: AppText.screenTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: state.isCashier
                    ? AppColors.infoTint
                    : AppColors.primaryTint,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(
                  color: state.isCashier
                      ? AppColors.info
                      : AppColors.primary,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    state.isCashier
                        ? Icons.visibility_outlined
                        : Icons.admin_panel_settings_outlined,
                    size: 13,
                    color: state.isCashier ? AppColors.info : AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    state.isCashier ? 'Consultation' : 'Gérant',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: state.isCashier ? AppColors.info : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        const Text(
          'Suivi quantitatif et valorisation des stocks disponibles',
          style: AppText.caption,
        ),
        const SizedBox(height: AppSpacing.md),

        // Summary Metric Cards
        _StoreSummaryGrid(
          totalKg: totalKg,
          totalBags: totalBags,
          totalValueXaf: totalValueXaf,
          criticalCount: criticalCount,
        ),
        const SizedBox(height: AppSpacing.lg),

        // Search & Filter Row
        TextField(
          onChanged: (String val) => setState(() => _search = val),
          style: AppText.body,
          decoration: const InputDecoration(
            hintText: 'Rechercher un produit (Maïs, Soja, code...)',
            prefixIcon: Icon(Icons.search, size: 20, color: AppColors.textMuted),
            contentPadding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: AppRadius.controlBorder,
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.controlBorder,
              borderSide: BorderSide(color: AppColors.border),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        // Filter chips (Tous, En stock, Stock critique)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              _FilterTabChip(
                label: 'Tous (${allProducts.length})',
                isSelected: _filterIndex == 0,
                onTap: () => setState(() => _filterIndex = 0),
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterTabChip(
                label: 'En stock (${allProducts.length - criticalCount})',
                isSelected: _filterIndex == 1,
                onTap: () => setState(() => _filterIndex = 1),
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterTabChip(
                label: 'Critique ($criticalCount)',
                isSelected: _filterIndex == 2,
                alert: criticalCount > 0,
                onTap: () => setState(() => _filterIndex = 2),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // List Header
        SectionHeading(
          title: 'Inventaire détaillé (${filtered.length})',
        ),
        const SizedBox(height: AppSpacing.sm),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.cardBorder,
              border: Border.all(color: AppColors.border),
            ),
            child: const Column(
              children: <Widget>[
                Icon(Icons.inventory_2_outlined,
                    size: 36, color: AppColors.textMuted),
                SizedBox(height: AppSpacing.sm),
                Text('Aucun produit trouvé', style: AppText.bodyStrong),
                SizedBox(height: AppSpacing.xs),
                Text(
                  'Aucun produit ne correspond à vos filtres actuels.',
                  style: AppText.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          for (final Product product in filtered)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _StockProductCard(
                product: product,
                isCashier: state.isCashier,
                onAddStock: () {
                  if (state.isCashier) {
                    ManagerPinDialog.show(
                      context: context,
                      title: 'Autorisation Gérant',
                      reason:
                          'Le réapprovisionnement de ${product.name} nécessite le code PIN Gérant.',
                      onAuthorized: () => state.openAddStock(product.id),
                    );
                  } else {
                    state.openAddStock(product.id);
                  }
                },
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ProductDetailsScreen(product: product),
                    ),
                  );
                },
              ),
            ),
      ],
    );
  }
}

class _StoreSummaryGrid extends StatelessWidget {
  const _StoreSummaryGrid({
    required this.totalKg,
    required this.totalBags,
    required this.totalValueXaf,
    required this.criticalCount,
  });

  final double totalKg;
  final int totalBags;
  final int totalValueXaf;
  final int criticalCount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth < 320
            ? constraints.maxWidth
            : (constraints.maxWidth - AppSpacing.sm) / 2;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: <Widget>[
            _MetricBox(
              width: width,
              title: 'TOTAL RESTANT',
              value: '${totalKg.toStringAsFixed(0)} KG',
              subtitle: 'Tous produits confondus',
              icon: Icons.scale_outlined,
              color: AppColors.primary,
            ),
            _MetricBox(
              width: width,
              title: 'SACS (50 KG)',
              value: '$totalBags sacs',
              subtitle: 'Stock en magasin',
              icon: Icons.inventory_2_outlined,
              color: const Color(0xFF0284C7),
            ),
            _MetricBox(
              width: width,
              title: 'VALEUR MAGASIN',
              value: formatXaf(totalValueXaf),
              subtitle: 'Valorisation marchande',
              icon: Icons.payments_outlined,
              color: const Color(0xFF059669),
            ),
            _MetricBox(
              width: width,
              title: 'ALERTES CRITIQUES',
              value: '$criticalCount référence${criticalCount > 1 ? 's' : ''}',
              subtitle: criticalCount > 0 ? 'Réapprovisionner vite' : 'Stock suffisant',
              icon: Icons.warning_amber_rounded,
              color: criticalCount > 0 ? AppColors.alert : AppColors.textMuted,
            ),
          ],
        );
      },
    );
  }
}

class _MetricBox extends StatelessWidget {
  const _MetricBox({
    required this.width,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final double width;
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: AppText.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.xxs),
              Icon(icon, size: 16, color: color),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: AppText.metricValue.copyWith(
              fontSize: 16,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            subtitle,
            style: AppText.caption.copyWith(fontSize: 11),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _FilterTabChip extends StatelessWidget {
  const _FilterTabChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.alert = false,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final Color activeColor = alert ? AppColors.alert : AppColors.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.chipBorder,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.s6,
        ),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : AppColors.surface,
          borderRadius: AppRadius.chipBorder,
          border: Border.all(
            color: isSelected ? activeColor : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppText.chip.copyWith(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _StockProductCard extends StatelessWidget {
  const _StockProductCard({
    required this.product,
    required this.onAddStock,
    required this.onTap,
    this.isCashier = false,
  });

  final Product product;
  final VoidCallback onAddStock;
  final VoidCallback onTap;
  final bool isCashier;

  @override
  Widget build(BuildContext context) {
    final bool isCritical = product.isCritical;
    final int bagCount = (product.stockKg / product.bagSizeKg).floor();
    final double leftoverKg = product.stockKg % product.bagSizeKg;
    final int stockValueXaf = (product.stockKg * product.pricePerKgXaf).round();

    // Progress bar calculation based on 500kg ideal reference
    final double progress = (product.stockKg / 500.0).clamp(0.0, 1.0);

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.cardBorder,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.cardBorder,
          border: Border.all(
            color: isCritical ? AppColors.alert.withValues(alpha: 0.5) : AppColors.border,
            width: isCritical ? 1.5 : 1.0,
          ),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x0A0F172A),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Product info top row
            Row(
              children: <Widget>[
                FeedThumbnail(
                  product: product,
                  size: 52,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              product.name,
                              style: AppText.itemTitle.copyWith(fontSize: 16),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _StatusBadge(isCritical: isCritical),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        '${product.code} • ${product.category.label}',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            // Stock numbers row
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: isCritical
                    ? AppColors.alert.withValues(alpha: 0.06)
                    : AppColors.chipBackground,
                borderRadius: AppRadius.controlBorder,
              ),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Expanded(
                        child: Text(
                          'Stock restant :',
                          style: AppText.caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${product.stockKg.toStringAsFixed(0)} KG',
                        style: AppText.metricValue.copyWith(
                          fontSize: 17,
                          color: isCritical ? AppColors.alert : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          leftoverKg > 0
                              ? '$bagCount sacs de ${product.bagSizeKg} kg + ${leftoverKg.toStringAsFixed(0)} kg'
                              : '$bagCount sacs de ${product.bagSizeKg} kg',
                          style: AppText.caption.copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'Valeur: ${formatXaf(stockValueXaf)}',
                        style: AppText.caption.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isCritical ? AppColors.alert : AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Seuil d\'alerte : ${product.minThresholdKg.toStringAsFixed(0)} KG',
                          style: AppText.caption.copyWith(
                            fontSize: 10,
                            color: isCritical ? AppColors.alert : AppColors.textMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        '${product.pricePerKgXaf} FCFA / kg',
                        style: AppText.caption.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Card Bottom Actions
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton.icon(
                    icon: Icon(
                      isCashier ? Icons.lock_outline : Icons.add,
                      size: 16,
                    ),
                    label: Text(
                      isCashier
                          ? 'Réapprovisionner (Gérant)'
                          : 'Réapprovisionner',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.controlBorder,
                      ),
                    ),
                    onPressed: onAddStock,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                IconButton(
                  icon: const Icon(Icons.chevron_right, color: AppColors.textMuted),
                  tooltip: 'Voir la fiche produit',
                  onPressed: onTap,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isCritical});

  final bool isCritical;

  @override
  Widget build(BuildContext context) {
    if (isCritical) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.alert.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.alert),
        ),
        child: Text(
          'CRITIQUE',
          style: AppText.caption.copyWith(
            color: AppColors.alert,
            fontWeight: FontWeight.w800,
            fontSize: 9,
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
      ),
      child: Text(
        'EN STOCK',
        style: AppText.caption.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: 9,
        ),
      ),
    );
  }
}
