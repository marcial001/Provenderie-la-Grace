import 'package:flutter/material.dart';

import '../../../models/payment_method.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

/// 2 x 2 selector for the checkout payment method.
class PaymentMethodSelector extends StatelessWidget {
  const PaymentMethodSelector({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final PaymentMethod selected;
  final ValueChanged<PaymentMethod> onSelect;

  @override
  Widget build(BuildContext context) {
    const List<PaymentMethod> methods = PaymentMethod.values;

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: _methodTile(methods[0])),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _methodTile(methods[1])),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: <Widget>[
            Expanded(child: _methodTile(methods[2])),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _methodTile(methods[3])),
          ],
        ),
      ],
    );
  }

  Widget _methodTile(PaymentMethod method) {
    return _PaymentTile(
      method: method,
      selected: method == selected,
      onTap: () => onSelect(method),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected ? AppColors.primary : AppColors.textSecondary;

    return Material(
      color: selected ? AppColors.primaryTint : AppColors.surface,
      borderRadius: AppRadius.cardBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardBorder,
        child: Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardBorder,
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(method.icon, size: 20, color: foreground),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  method.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyStrong.copyWith(
                    fontSize: 13.5,
                    color: foreground,
                  ),
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle,
                  size: 16,
                  color: AppColors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
