import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';

/// Bottom sheet that lets the cashier override the price for a cart line.
///
/// The unit price (XAF / KG) and the line total stay in sync: editing either
/// field recalculates the other. Returns the chosen unit price, or null when
/// the cashier cancels.
class PriceEditSheet extends StatefulWidget {
  const PriceEditSheet({
    super.key,
    required this.productName,
    required this.quantityKg,
    required this.initialUnitPriceXaf,
  });

  final String productName;
  final int quantityKg;
  final int initialUnitPriceXaf;

  /// Opens the sheet and resolves to the new unit price (or null on cancel).
  static Future<int?> show(
    BuildContext context, {
    required String productName,
    required int quantityKg,
    required int initialUnitPriceXaf,
  }) {
    return showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) => PriceEditSheet(
        productName: productName,
        quantityKg: quantityKg,
        initialUnitPriceXaf: initialUnitPriceXaf,
      ),
    );
  }

  @override
  State<PriceEditSheet> createState() => _PriceEditSheetState();
}

class _PriceEditSheetState extends State<PriceEditSheet> {
  late final TextEditingController _unitController;
  late final TextEditingController _totalController;

  @override
  void initState() {
    super.initState();
    _unitController = TextEditingController(text: '${widget.initialUnitPriceXaf}');
    _totalController = TextEditingController(
      text: '${widget.initialUnitPriceXaf * widget.quantityKg}',
    );
  }

  @override
  void dispose() {
    _unitController.dispose();
    _totalController.dispose();
    super.dispose();
  }

  void _onUnitChanged(String value) {
    final int? unit = int.tryParse(value);
    if (unit == null) return;
    _totalController.text = '${unit * widget.quantityKg}';
  }

  void _onTotalChanged(String value) {
    final int? total = int.tryParse(value);
    if (total == null || widget.quantityKg == 0) return;
    _unitController.text = '${(total / widget.quantityKg).round()}';
  }

  @override
  Widget build(BuildContext context) {
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.sheetBorder,
        ),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('Override price', style: AppText.sectionTitle),
            const SizedBox(height: 2),
            Text(
              '${widget.productName} · ${widget.quantityKg} KG',
              style: AppText.caption,
            ),
            const SizedBox(height: AppSpacing.xl),
            _PriceField(
              label: 'Unit price (XAF / KG)',
              controller: _unitController,
              onChanged: _onUnitChanged,
            ),
            const SizedBox(height: AppSpacing.lg),
            _PriceField(
              label: 'Line total (XAF)',
              controller: _totalController,
              onChanged: _onTotalChanged,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Edit either field — the other updates automatically.',
              style: AppText.caption.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _apply,
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _apply() {
    final int? unit = int.tryParse(_unitController.text);
    if (unit == null || unit <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid unit price')),
      );
      return;
    }
    Navigator.of(context).pop(unit);
  }
}

class _PriceField extends StatelessWidget {
  const _PriceField({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: AppText.label.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          onChanged: onChanged,
          keyboardType: TextInputType.number,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          style: AppText.bodyStrong,
          decoration: InputDecoration(
            suffixText: kCurrencyCode,
            suffixStyle: AppText.caption.copyWith(color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }
}
