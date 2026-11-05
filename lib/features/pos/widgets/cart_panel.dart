import 'package:flutter/material.dart';

import '../../../components/app_button.dart';
import '../../../models/cart_line.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';
import 'cart_line_card.dart';

/// The "Current sale" panel on the right-hand side of the POS screen.
///
/// Holds the cart lines, the running totals and the confirm button — the
/// wireframe's whole checkout column. It is deliberately stateless: every
/// mutation is delegated to [AppState] through the callbacks.
///
/// Settlement is cash only. The sale is taken over a local shop counter, so
/// there is no payment choice to present and no method to record.
class CartPanel extends StatelessWidget {
  const CartPanel({
    super.key,
    required this.lines,
    required this.totalKg,
    required this.totalXaf,
    required this.onQuantityDelta,
    required this.onPriceChanged,
    required this.onRemoveLine,
    required this.onClear,
    required this.onConfirm,
  });

  final List<CartLine> lines;

  /// Combined weight of the cart, in kilograms.
  final double totalKg;

  /// Amount payable, in XAF.
  final int totalXaf;

  /// Adjusts a line by ±5 KG; `index` identifies the line.
  final void Function(int index, double deltaKg) onQuantityDelta;

  /// Applies an overridden unit price to a line.
  final void Function(int index, int unitPriceXaf) onPriceChanged;

  final ValueChanged<int> onRemoveLine;

  final VoidCallback onClear;

  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final bool isEmpty = lines.isEmpty;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.shopping_cart_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text('Current sale', style: AppText.itemTitle),
              ),
              if (!isEmpty)
                GestureDetector(
                  onTap: onClear,
                  child: Text(
                    'Clear',
                    style: AppText.caption.copyWith(
                      color: AppColors.alert,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.sm),
          if (isEmpty)
            _EmptyCart()
          else ...<Widget>[
            for (int index = 0; index < lines.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: CartLineCard(
                  key: ValueKey<String>(lines[index].product.id),
                  line: lines[index],
                  onQuantityDelta: (double delta) =>
                      onQuantityDelta(index, delta),
                  onPriceChanged: (int price) =>
                      onPriceChanged(index, price),
                  onRemove: () => onRemoveLine(index),
                ),
              ),
            const SizedBox(height: AppSpacing.xxs),
            _TotalsRow(
              label: 'Total weight',
              value: '${formatQuantityValue(totalKg)} KG',
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.s10),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: AppRadius.controlBorder,
                border: Border.all(color: AppColors.primaryTintStrong),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'TOTAL TO PAY',
                      style: AppText.sectionLabel.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Text(
                    formatXaf(totalXaf),
                    style: AppText.total.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.chipBackground,
                borderRadius: AppRadius.controlBorder,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(
                    Icons.payments_outlined,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Payment Method: Cash collected at counter',
                      style: AppText.caption.copyWith(
                        color: AppColors.textStrong,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: isEmpty
                ? 'Cart is empty'
                : 'Confirm sale & print receipt',
            icon: Icons.print_outlined,
            trailingIcon: isEmpty ? null : Icons.arrow_forward,
            emphasised: true,
            enabled: !isEmpty,
            onPressed: onConfirm,
          ),
        ],
      ),
    );
  }
}

/// Placeholder shown while the cart holds nothing.
class _EmptyCart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: AppColors.chipBackground,
        borderRadius: AppRadius.controlBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          const Icon(
            Icons.shopping_basket_outlined,
            size: 36,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Cart is empty', style: AppText.bodyStrong.copyWith(fontSize: 16)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Select animal feeds from the Inventory or tap a product image to view details and add items to this sale.',
            style: AppText.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// One label/value line in the cart totals.
class _TotalsRow extends StatelessWidget {
  const _TotalsRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(label, style: AppText.caption)),
        Text(
          value,
          style: AppText.figure.copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }
}
