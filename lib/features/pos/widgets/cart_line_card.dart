import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../models/cart_line.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';

/// A single line in the POS cart.
///
/// Combines the wireframe's three controls: a −5 / +5 KG stepper, an editable
/// unit price (shown in amber once it differs from the product default) and the
/// derived subtotal. The price is edited inline — tapping the price swaps in a
/// field with a confirm tick, which is what the prototype does.
class CartLineCard extends StatefulWidget {
  const CartLineCard({
    super.key,
    required this.line,
    required this.onQuantityDelta,
    required this.onPriceChanged,
    required this.onRemove,
  });

  final CartLine line;

  /// Called with -5 or +5 when the stepper is used.
  final ValueChanged<double> onQuantityDelta;

  /// Called when the cashier confirms an overridden unit price.
  final ValueChanged<int> onPriceChanged;

  final VoidCallback onRemove;

  /// Step applied by the quantity buttons, in kilograms.
  static const double stepKg = 5;

  @override
  State<CartLineCard> createState() => _CartLineCardState();
}

class _CartLineCardState extends State<CartLineCard> {
  bool _isEditingPrice = false;
  late final TextEditingController _priceController = TextEditingController(
    text: '${widget.line.unitPriceXaf}',
  );

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  void _startEditing() {
    setState(() {
      _priceController.text = '${widget.line.unitPriceXaf}';
      _isEditingPrice = true;
    });
  }

  void _confirmPrice() {
    final int? parsed = int.tryParse(_priceController.text);
    if (parsed != null && parsed >= 0) {
      widget.onPriceChanged(parsed);
    }
    setState(() => _isEditingPrice = false);
  }

  @override
  Widget build(BuildContext context) {
    final CartLine line = widget.line;
    final bool isOverridden = line.hasCustomPrice;

    final int wholeBags = (line.quantityKg / 50).floor();
    final double remainderKg = line.quantityKg % 50;
    String? bagDescription;
    if (remainderKg == 0 && wholeBags > 0) {
      bagDescription = '$wholeBags sac${wholeBags > 1 ? 's' : ''} (50 KG)';
    } else if (wholeBags > 0) {
      bagDescription = '$wholeBags sac${wholeBags > 1 ? 's' : ''} + ${formatQuantityValue(remainderKg)} KG';
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s10),
      decoration: BoxDecoration(
        color: AppColors.chipBackground,
        borderRadius: AppRadius.controlBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      line.product.name,
                      style: AppText.itemTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Wrap(
                      spacing: 4,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          'Code: ${line.product.code}',
                          style: AppText.metaMono,
                        ),
                        if (bagDescription != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: const Color(0xFFFDE68A),
                              ),
                            ),
                            child: Text(
                              bagDescription,
                              style: AppText.captionSmall.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFB45309),
                              ),
                            ),
                          ),
                        InkWell(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            widget.onQuantityDelta(50);
                          },
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              '+50kg',
                              style: AppText.captionSmall.copyWith(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onRemove();
                },
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              _Stepper(
                quantityKg: line.quantityKg,
                onDelta: (double delta) {
                  HapticFeedback.selectionClick();
                  widget.onQuantityDelta(delta);
                },
              ),
              const Spacer(),
              if (_isEditingPrice)
                _PriceEditor(
                  controller: _priceController,
                  onConfirm: _confirmPrice,
                )
              else
                _PriceButton(
                  unitPriceXaf: line.unitPriceXaf,
                  isOverridden: isOverridden,
                  onTap: _startEditing,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  bagDescription != null
                      ? 'Sous-total (${formatQuantityValue(line.quantityKg)} KG [$bagDescription] x ${line.unitPriceXaf} XAF)'
                      : 'Sous-total (${formatQuantityValue(line.quantityKg)} KG x ${line.unitPriceXaf} XAF)',
                  style: AppText.captionSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                formatXaf(line.totalXaf),
                style: AppText.figure.copyWith(color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The −5 / +5 KG control.
class _Stepper extends StatelessWidget {
  const _Stepper({required this.quantityKg, required this.onDelta});

  final double quantityKg;
  final ValueChanged<double> onDelta;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepButton(
            icon: Icons.remove,
            tooltip: '-${CartLineCard.stepKg.toInt()} KG',
            onTap: () => onDelta(-CartLineCard.stepKg),
          ),
          SizedBox(
            width: 56,
            child: Text(
              '${formatQuantityValue(quantityKg)} KG',
              style: AppText.figure,
              textAlign: TextAlign.center,
            ),
          ),
          _StepButton(
            icon: Icons.add,
            tooltip: '+${CartLineCard.stepKg.toInt()} KG',
            onTap: () => onDelta(CartLineCard.stepKg),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(
            minWidth: 44,
            minHeight: 44,
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Icon(icon, size: 16, color: AppColors.textStrong),
        ),
      ),
    );
  }
}

/// The unit-price chip; amber once the price has been overridden.
class _PriceButton extends StatelessWidget {
  const _PriceButton({
    required this.unitPriceXaf,
    required this.isOverridden,
    required this.onTap,
  });

  final int unitPriceXaf;
  final bool isOverridden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Modifier le prix unitaire',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Ink(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: isOverridden
                  ? AppColors.accentTint
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: isOverridden
                    ? AppColors.accent
                    : AppColors.borderStrong,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  '$unitPriceXaf XAF/KG',
                  style: AppText.figure.copyWith(
                    color: isOverridden
                        ? AppColors.accentText
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                const Icon(
                  Icons.edit,
                  size: 12,
                  color: AppColors.accent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Inline price field with a confirm tick.
class _PriceEditor extends StatelessWidget {
  const _PriceEditor({required this.controller, required this.onConfirm});

  final TextEditingController controller;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.primary),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: 64,
            child: TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              style: AppText.figure,
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onSubmitted: (_) => onConfirm(),
            ),
          ),
          Text('XAF', style: AppText.captionSmall),
          InkWell(
            onTap: onConfirm,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.xxs),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: const Icon(
                Icons.check,
                size: 13,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
