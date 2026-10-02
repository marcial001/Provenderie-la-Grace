import 'package:flutter/material.dart';

import '../../../components/avatar_circle.dart';
import '../../../components/status_badge.dart';
import '../../../models/avatar_preset.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';

/// Profile hero: large avatar (tap to change), name, role and presence.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.preset,
    required this.name,
    required this.role,
    required this.isOnline,
    required this.onEditAvatar,
  });

  final AvatarPreset preset;
  final String name;
  final String role;
  final bool isOnline;
  final VoidCallback onEditAvatar;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        GestureDetector(
          onTap: onEditAvatar,
          child: Stack(
            children: <Widget>[
              AvatarCircle(
                preset: preset,
                size: 92,
                showStatus: true,
                isOnline: isOnline,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 2),
                  ),
                  child: const Icon(
                    Icons.photo_camera_outlined,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(name, style: AppText.screenTitle),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            StatusBadge(
              label: role,
              foreground: AppColors.primary,
              background: AppColors.primaryTint,
              icon: Icons.badge_outlined,
            ),
            const SizedBox(width: AppSpacing.sm),
            StatusBadge(
              label: isOnline ? 'Online' : 'Offline',
              foreground:
                  isOnline ? AppColors.success : AppColors.textSecondary,
              background:
                  isOnline ? AppColors.successTint : AppColors.chipBackground,
              icon: isOnline ? Icons.wifi : Icons.wifi_off,
            ),
          ],
        ),
      ],
    );
  }
}
