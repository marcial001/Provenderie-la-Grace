import 'package:flutter/material.dart';

import '../../components/app_button.dart';
import '../../components/avatar_circle.dart';
import '../../components/modal_shell.dart';
import '../../models/avatar_preset.dart';
import '../../models/operator_profile.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../utils/currency.dart';

/// The operator dialog opened from the header avatar.
///
/// Content follows the app's own profile spec — name, role, telephone,
/// connection state and today's sales — presented in the wireframe's modal
/// styling. It deliberately shows the same facts as the Profile tab so the two
/// never contradict each other.
class ProfileDialog extends StatelessWidget {
  const ProfileDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final OperatorProfile operator = state.operator;

    return ModalShell(
      title: 'Operator profile',
      onClose: state.closeProfile,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: AvatarCircle(
              presetIndex: operator.avatarIndex,
              size: 76,
              isOnline: operator.isOnline,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: Text(operator.name, style: AppText.brand),
          ),
          const SizedBox(height: 2),
          Center(
            child: Text(
              operator.role,
              style: AppText.bodyStrong.copyWith(color: AppColors.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.chipBackground,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: <Widget>[
                _InfoRow(
                  label: 'Telephone',
                  value: operator.phone,
                  isMono: true,
                ),
                const Divider(
                  height: AppSpacing.lg,
                  color: AppColors.border,
                ),
                _InfoRow(
                  label: 'Status',
                  value: operator.isOnline ? 'Online' : 'Offline',
                  valueColor: operator.isOnline
                      ? AppColors.successText
                      : AppColors.textSubtle,
                ),
                const Divider(
                  height: AppSpacing.lg,
                  color: AppColors.border,
                ),
                _InfoRow(
                  label: 'Sales today',
                  value: formatXaf(operator.salesTodayXaf),
                  isMono: true,
                  valueColor: AppColors.primary,
                ),
                const Divider(
                  height: AppSpacing.lg,
                  color: AppColors.border,
                ),
                _InfoRow(
                  label: 'Currency',
                  value: 'XAF (FCFA)',
                  isMono: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: AppButton(
                  label: operator.isOnline ? 'Go offline' : 'Go online',
                  variant: AppButtonVariant.secondary,
                  icon: operator.isOnline
                      ? Icons.cloud_off_outlined
                      : Icons.cloud_done_outlined,
                  onPressed: state.toggleOnline,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'Log out',
                  variant: AppButtonVariant.dark,
                  icon: Icons.logout,
                  onPressed: state.requestLogOut,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Close',
            variant: AppButtonVariant.secondary,
            onPressed: state.closeProfile,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Change your avatar from the Profile tab '
            '(${kAvatarPresets.length} presets available).',
            style: AppText.captionSmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// One label/value line inside the profile summary.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.isMono = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isMono;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(label, style: AppText.body),
        ),
        Text(
          value,
          style: (isMono ? AppText.figure : AppText.bodyStrong).copyWith(
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
