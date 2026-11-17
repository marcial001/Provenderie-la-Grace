import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../components/app_button.dart';
import '../../../models/cart_line.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';
import 'cart_line_card.dart';
import 'change_calculator_dialog.dart';

/// The "Current sale" panel on the POS / Cart & Checkout screen.
///
/// Holds the cart lines, totals, the cash change calculator popup block,
/// and the cash sale confirmation button.
class CartPanel extends StatefulWidget {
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
    this.onConfirmWithCash,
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

  final void Function(int cashGiven, int changeDue)? onConfirmWithCash;

  @override
  State<CartPanel> createState() => _CartPanelState();
}

class _CartPanelState extends State<CartPanel> {
  int? _cashGiven;

  void _openCalculator(BuildContext context) {
    if (widget.lines.isEmpty) {
      return;
    }
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext ctx) => ChangeCalculatorDialog(
        totalXaf: widget.totalXaf,
        initialCashGiven: _cashGiven,
        onApply: (int amount) {
          setState(() {
            _cashGiven = amount;
          });
        },
      ),
    );
  }

  void _handleConfirm() {
    HapticFeedback.lightImpact();
    if (_cashGiven != null &&
        _cashGiven! >= widget.totalXaf &&
        widget.onConfirmWithCash != null) {
      widget.onConfirmWithCash!(_cashGiven!, _cashGiven! - widget.totalXaf);
    } else {
      widget.onConfirm();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEmpty = widget.lines.isEmpty;
    final int? cashGiven = _cashGiven;
    final bool hasValidCashGiven =
        cashGiven != null && cashGiven >= widget.totalXaf;
    final int changeDue = hasValidCashGiven ? cashGiven - widget.totalXaf : 0;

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
                child: Text('Vente en cours', style: AppText.itemTitle),
              ),
              if (!isEmpty)
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() => _cashGiven = null);
                    widget.onClear();
                  },
                  child: Text(
                    'Vider le panier',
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
            for (int index = 0; index < widget.lines.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: CartLineCard(
                  key: ValueKey<String>(widget.lines[index].product.id),
                  line: widget.lines[index],
                  onQuantityDelta: (double delta) =>
                      widget.onQuantityDelta(index, delta),
                  onPriceChanged: (int price) =>
                      widget.onPriceChanged(index, price),
                  onRemove: () => widget.onRemoveLine(index),
                ),
              ),
            const SizedBox(height: AppSpacing.xxs),
            _TotalsRow(
              label: 'Poids total',
              value: '${formatQuantityValue(widget.totalKg)} KG',
            ),
            const SizedBox(height: AppSpacing.xs),

            // TOTAL TO PAY Box with Tiny Calculator Icon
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
                      'TOTAL À PAYER',
                      style: AppText.sectionLabel.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Text(
                    formatXaf(widget.totalXaf),
                    style: AppText.total.copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(width: AppSpacing.sm),

                  // Tiny Calculator Icon Button
                  Tooltip(
                    message: 'Calculateur de monnaie',
                    child: InkWell(
                      onTap: () => _openCalculator(context),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x33000000),
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.calculate_outlined,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Cash Tendered & Change Banner (if calculated)
            if (hasValidCashGiven) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: AppRadius.controlBorder,
                  border: Border.all(color: const Color(0xFF10B981)),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.check_circle,
                      size: 16,
                      color: Color(0xFF047857),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Reçu : ${formatXaf(cashGiven)}',
                            style: AppText.caption.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Monnaie à rendre : ${formatXaf(changeDue)}',
                            style: AppText.bodyStrong.copyWith(
                              color: const Color(0xFF047857),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.edit,
                        size: 16,
                        color: Color(0xFF047857),
                      ),
                      tooltip: 'Modifier le montant',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                      onPressed: () => _openCalculator(context),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.xs),

            // Payment Method Row with quick calculator access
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
                      'Paiement : Espèces au comptoir',
                      style: AppText.caption.copyWith(
                        color: AppColors.textStrong,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => _openCalculator(context),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.calculate_outlined,
                          size: 15,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          hasValidCashGiven ? 'Re-calculer' : 'Calculer monnaie',
                          style: AppText.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: isEmpty
                ? 'Panier vide'
                : (hasValidCashGiven
                    ? 'Valider vente (${formatXaf(widget.totalXaf)})'
                    : 'Valider la vente & imprimer'),
            icon: Icons.print_outlined,
            trailingIcon: isEmpty ? null : Icons.arrow_forward,
            emphasised: true,
            enabled: !isEmpty,
            onPressed: _handleConfirm,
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
          Text('Votre panier est vide', style: AppText.bodyStrong.copyWith(fontSize: 16)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Sélectionnez des aliments dans le catalogue ou appuyez sur un produit pour l\'ajouter à cette vente.',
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
