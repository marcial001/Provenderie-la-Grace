import 'package:flutter/material.dart';

import '../navigation/app_section.dart';
import '../services/supabase_service.dart';
import '../state/app_state.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/date_format.dart';
import 'avatar_circle.dart';

/// The green application header shown above every screen.
///
/// Mirrors the wireframe's `Header.tsx`: a brand tile with the business name
/// and today's date on the left, and on the right a bell carrying the live
/// low-stock count plus the operator chip that opens the profile dialog.
///
/// Features a live Cloud / Local synchronization indicator showing whether
/// Supabase Realtime is connected or local SQLite fallback is active.
class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final int criticalCount = state.criticalCount;
    final bool isCloudOnline =
        SupabaseService.instance.isInitialized && state.operator.isOnline;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Color(0x1A0F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.3),
              ),
            ),
            child: const Icon(
              Icons.agriculture,
              size: 20,
              color: AppColors.accentBright,
            ),
          ),
          const SizedBox(width: AppSpacing.s10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        'Provenderie La Grâce',
                        style: AppText.brand.copyWith(color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Tooltip(
                      message: isCloudOnline
                          ? 'Cloud Supabase connecté'
                          : 'Mode hors-ligne (SQLite)',
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: isCloudOnline
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFF59E0B),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            isCloudOnline ? 'En ligne' : 'Hors-ligne',
                            style: AppText.captionSmall.copyWith(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: isCloudOnline
                                  ? const Color(0xFF86EFAC)
                                  : const Color(0xFFFDE68A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 12,
                      color: AppColors.accentBright,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        formatHeaderDate(DateTime.now()),
                        style: AppText.headerMeta.copyWith(
                          color: AppColors.onPrimaryMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          _HeaderIconButton(
            icon: Icons.notifications_none,
            badgeCount: criticalCount,
            onTap: () => state.selectSection(AppSection.inventory),
            tooltip: 'Stock alerts',
          ),
          const SizedBox(width: AppSpacing.sm),
          _OperatorChip(
            presetIndex: state.operator.avatarIndex,
            onTap: state.openProfile,
          ),
        ],
      ),
    ),
  ),
);
  }
}

/// Square icon button used for the header's low-stock bell.
class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.badgeCount,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final int badgeCount;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.primarySurface.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: AppColors.primaryDark.withValues(alpha: 0.6),
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Icon(icon, size: 18, color: AppColors.accentBright),
              if (badgeCount > 0)
                Positioned(
                  top: -7,
                  right: -7,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: AppColors.alert,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary, width: 1),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$badgeCount',
                      style: AppText.codeChip.copyWith(color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The operator's avatar pill; tapping it opens the profile dialog.
class _OperatorChip extends StatelessWidget {
  const _OperatorChip({required this.presetIndex, required this.onTap});

  final int presetIndex;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        padding: const EdgeInsets.fromLTRB(3, 3, 8, 3),
        decoration: BoxDecoration(
          color: AppColors.primarySurface.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: AppColors.primaryLight.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AvatarCircle(
              presetIndex: presetIndex,
              size: 26,
              showRing: false,
            ),
            const SizedBox(width: AppSpacing.s6),
            const Icon(
              Icons.verified_user_outlined,
              size: 15,
              color: AppColors.accentBright,
            ),
          ],
        ),
      ),
    );
  }
}
