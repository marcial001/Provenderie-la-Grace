import 'package:flutter/material.dart';

import '../../components/section_header.dart';
import '../../components/status_badge.dart';
import '../../data/mock_data.dart';
import '../../models/cart_line.dart';
import '../../models/payment_method.dart';
import '../../models/product.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/currency.dart';
import 'widgets/cart_line_tile.dart';
import 'widgets/cart_summary.dart';
import 'widgets/payment_method_selector.dart';
import 'widgets/price_edit_sheet.dart';
import 'widgets/product_pick_tile.dart';

/// Screen 3 — New Sale (Point of Sale / Checkout).
class PosScreen extends StatefulWidget {
  const PosScreen({super.key, this.products = MockData.products});

  final List<Product> products;

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final List<CartLine> _cart = <CartLine>[];
  PaymentMethod _payment = PaymentMethod.mtnMomo;

  int get _totalKg =>
      _cart.fold<int>(0, (int sum, CartLine line) => sum + line.quantityKg);

  int get _totalXaf =>
      _cart.fold<int>(0, (int sum, CartLine line) => sum + line.totalXaf);

  int _quantityFor(Product product) {
    for (final CartLine line in _cart) {
      if (line.product.id == product.id) return line.quantityKg;
    }
    return 0;
  }

  void _increment(Product product) {
    setState(() {
      final int index = _cart.indexWhere(
        (CartLine line) => line.product.id == product.id,
      );
      if (index == -1) {
        _cart.add(CartLine.fromProduct(product));
      } else {
        _cart[index] = _cart[index].copyWith(
          quantityKg: _cart[index].quantityKg + 1,
        );
      }
    });
  }

  void _decrement(Product product) {
    setState(() {
      final int index = _cart.indexWhere(
        (CartLine line) => line.product.id == product.id,
      );
      if (index == -1) return;
      final CartLine line = _cart[index];
      if (line.quantityKg <= 1) {
        _cart.removeAt(index);
      } else {
        _cart[index] = line.copyWith(quantityKg: line.quantityKg - 1);
      }
    });
  }

  void _removeAt(int index) {
    setState(() => _cart.removeAt(index));
  }

  Future<void> _editPrice(int index) async {
    final CartLine line = _cart[index];
    final int? unit = await PriceEditSheet.show(
      context,
      productName: line.product.name,
      quantityKg: line.quantityKg,
      initialUnitPriceXaf: line.unitPriceXaf,
    );
    if (unit == null || !mounted) return;
    setState(() => _cart[index] = line.copyWith(unitPriceXaf: unit));
  }

  Future<void> _confirmSale() async {
    final int total = _totalXaf;
    final String method = _payment.label;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardBorder),
        title: const Text('Confirm sale', style: AppText.sectionTitle),
        content: Text(
          'Record a sale of ${formatXaf(total)} paid by $method and send the '
          'receipt to the printer?',
          style: AppText.body.copyWith(color: AppColors.textSecondary),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _cart.clear());
    messenger.showSnackBar(
      SnackBar(content: Text('Sale recorded · ${formatXaf(total)} · $method')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.navBarOverhang + AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('New Sale', style: AppText.screenTitle),
            const SizedBox(height: 2),
            Text('Point of Sale · Checkout', style: AppText.caption),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeader(title: 'Products'),
            _buildProductGrid(),
            const SizedBox(height: AppSpacing.xxl),
            _buildCartHeader(),
            const SizedBox(height: AppSpacing.md),
            _buildCartBody(),
            const SizedBox(height: AppSpacing.xxl),
            const SectionHeader(title: 'Payment Method'),
            PaymentMethodSelector(
              selected: _payment,
              onSelect: (PaymentMethod method) =>
                  setState(() => _payment = method),
            ),
            const SizedBox(height: AppSpacing.xl),
            CartSummary(
              lineCount: _cart.length,
              totalKg: _totalKg,
              totalXaf: _totalXaf,
              enabled: _cart.isNotEmpty,
              onConfirm: _confirmSale,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.9,
      ),
      itemCount: widget.products.length,
      itemBuilder: (BuildContext context, int index) {
        final Product product = widget.products[index];
        return ProductPickTile(
          product: product,
          quantityKg: _quantityFor(product),
          onIncrement: () => _increment(product),
          onDecrement: () => _decrement(product),
        );
      },
    );
  }

  Widget _buildCartHeader() {
    return Row(
      children: <Widget>[
        const Text('Cart', style: AppText.sectionTitle),
        const SizedBox(width: AppSpacing.sm),
        if (_cart.isNotEmpty)
          StatusBadge(
            compact: true,
            label: '${_cart.length} item${_cart.length == 1 ? '' : 's'} · $_totalKg KG',
            foreground: AppColors.primary,
            background: AppColors.primaryTint,
          ),
      ],
    );
  }

  Widget _buildCartBody() {
    if (_cart.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.cardBorder,
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: <Widget>[
            const Icon(
              Icons.shopping_cart_outlined,
              size: 30,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Cart is empty — add products above',
              style: AppText.caption.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    return Column(
      children: <Widget>[
        for (int i = 0; i < _cart.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: CartLineTile(
              line: _cart[i],
              onIncrement: () => _increment(_cart[i].product),
              onDecrement: () => _decrement(_cart[i].product),
              onRemove: () => _removeAt(i),
              onEditPrice: () => _editPrice(i),
            ),
          ),
      ],
    );
  }
}
