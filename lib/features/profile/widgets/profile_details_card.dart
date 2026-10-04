import 'package:flutter/material.dart';

import '../../../models/operator_profile.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

/// The settings list under the Profile identity card.
///
/// Rows cover the operator's own facts (telephone, role) and the shop's
/// operating settings the wireframe also lists (currency, stock unit, receipt
/// printer). Values are read-only text until the settings layer is connected.
class ProfileDetailsCard extends StatelessWidget {
  const ProfileDetailsCard({super.key, required this.operator});

  final OperatorProfile operator;

  @override
  Widget build(BuildContext context) {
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
          _DetailRow(
            icon: Icons.phone_outlined,
            label: 'Telephone',
            value: operator.phone,
            isMono: true,
          ),
          const Divider(height: 1),
          _DetailRow(
            icon: Icons.badge_outlined,
            label: 'Role',
            value: operator.role,
          ),
          const Divider(height: 1),
          const _DetailRow(
            icon: Icons.payments_outlined,
            label: 'Currency',
            value: 'XAF (FCFA)',
            isMono: true,
          ),
          const Divider(height: 1),
          const _DetailRow(
            icon: Icons.scale_outlined,
            label: 'Stock unit',
            value: 'Kilogram (KG)',
          ),
          const Divider(height: 1),
          const _DetailRow(
            icon: Icons.print_outlined,
            label: 'Receipt printer',
            value: 'Default till printer',
          ),
        ],
      ),
    );
  }
}

/// One labelled row with a leading icon tile.
class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isMono = false,
  });

  final IconData icon;
  final String label;
  final String value;

  /// Renders the value in the monospace face (numbers and codes).
  final bool isMono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s10),
      child: Row(
        children: <Widget>[
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 14, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: AppText.body,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              value,
              style: (isMono ? AppText.figure : AppText.bodyStrong),
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
