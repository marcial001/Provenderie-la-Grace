import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

/// Kilogram quantity control used on product tiles and cart lines.
///
/// When the quantity is zero it renders a single "Add" button; otherwise it
/// shows a minus button, the quantity and a plus button.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantityKg,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantityKg;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  static const double _buttonSize = 32;

  @override
  Widget build(BuildContext context) {
    if (quantityKg <= 0) {
      return Material(
        color: AppColors.primary,
        borderRadius: AppRadius.chipBorder,
        child: InkWell(
          onTap: onIncrement,
          borderRadius: AppRadius.chipBorder,
          child: Container(
            height: _buttonSize,
            width: double.infinity,
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(Icons.add, size: 16, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  'Add',
                  style: AppText.label.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: <Widget>[
        _StepperButton(icon: Icons.remove, size: _buttonSize, onTap: onDecrement),
        Expanded(
          child: Text(
            '$quantityKg KG',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.bodyStrong.copyWith(fontSize: 13.5),
          ),
        ),
        _StepperButton(icon: Icons.add, size: _buttonSize, onTap: onIncrement),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.size,
    required this.onTap,
  });

  final IconData icon;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryTint,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: 17, color: AppColors.primary),
        ),
      ),
    );
  }
}
