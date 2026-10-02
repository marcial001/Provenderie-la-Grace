import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/currency.dart';

/// Totals block plus the primary "Confirm Sale & Print Receipt" action.
class CartSummary extends StatelessWidget {
  const CartSummary({
    super.key,
    required this.lineCount,
    required this.totalKg,
    required this.totalXaf,
    required this.onConfirm,
    required this.enabled,
  });

  final int lineCount;
  final int totalKg;
  final int totalXaf;
  final VoidCallback onConfirm;

  /// Disabled while the cart is empty.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          _SummaryRow(label: 'Items', value: '$lineCount'),
          const SizedBox(height: AppSpacing.sm),
          _SummaryRow(label: 'Total quantity', value: '$totalKg KG'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Divider(height: 1, color: AppColors.border),
          ),
          Row(
            children: <Widget>[
              Text('TOTAL', style: AppText.sectionTitle),
              const Spacer(),
              Text(
                formatXaf(totalXaf),
                style: AppText.metric.copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: enabled ? onConfirm : null,
              icon: const Icon(Icons.print_outlined, size: 20),
              label: const Text('Confirm Sale & Print Receipt'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(label, style: AppText.caption),
        const Spacer(),
        Text(
          value,
          style: AppText.caption.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
