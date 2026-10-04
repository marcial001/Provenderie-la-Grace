import 'package:flutter/material.dart';

import '../../../models/payment_method.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

/// The three payment buttons at the bottom of the POS cart.
///
/// Cash, Mobile Money and Credit, matching the wireframe's single "Mobile
/// Money" entry rather than the earlier build's separate MTN and Orange
/// buttons — the till only needs to know which channel was used.
class PaymentMethodSelector extends StatelessWidget {
  const PaymentMethodSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final PaymentMethod selected;
  final ValueChanged<PaymentMethod> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: PaymentMethod.values.map((PaymentMethod method) {
        final bool isSelected = method == selected;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: method == PaymentMethod.values.last
                  ? 0
                  : AppSpacing.sm,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onSelected(method),
                borderRadius: AppRadius.controlBorder,
                child: Ink(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.s10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.surface,
                    borderRadius: AppRadius.controlBorder,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        method.icon,
                        size: 16,
                        color: isSelected
                            ? AppColors.accentBright
                            : AppColors.textSubtle,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        method.label,
                        style: AppText.button.copyWith(
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
