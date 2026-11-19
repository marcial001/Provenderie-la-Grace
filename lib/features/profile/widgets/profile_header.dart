import 'package:flutter/material.dart';

import '../../../components/avatar_circle.dart';
import '../../../models/operator_profile.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

/// The identity card at the top of the Profile screen.
///
/// Shows the operator's avatar with a "Change avatar" action beneath it, then
/// the name, the role and a live online/offline pill. Content follows the
/// client's own profile spec; the presentation follows the wireframe.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.operator,
    required this.onChangeAvatar,
  });

  final OperatorProfile operator;

  /// Opens the avatar picker.
  final VoidCallback onChangeAvatar;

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
          AvatarCircle(
            presetIndex: operator.avatarIndex,
            size: 88,
            isOnline: operator.isOnline,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            operator.name,
            style: AppText.brand.copyWith(fontSize: 18),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            operator.role,
            style: AppText.bodyStrong.copyWith(color: AppColors.primary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.s10),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xxs,
            ),
            decoration: BoxDecoration(
              color: operator.isOnline
                  ? AppColors.successTint
                  : const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(
                color: operator.isOnline
                    ? AppColors.successBorder
                    : const Color(0xFFFECACA),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: operator.isOnline
                        ? AppColors.successText
                        : const Color(0xFFDC2626),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  operator.isOnline ? 'En ligne' : 'Hors-ligne',
                  style: AppText.captionSmall.copyWith(
                    color: operator.isOnline
                        ? AppColors.successText
                        : const Color(0xFFDC2626),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: onChangeAvatar,
            icon: const Icon(Icons.face_retouching_natural, size: 16),
            label: const Text('Change avatar'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.borderStrong),
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.controlBorder,
              ),
              textStyle: AppText.button,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.s10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
