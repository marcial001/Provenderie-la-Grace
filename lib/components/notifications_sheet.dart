import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/product.dart';
import '../navigation/app_section.dart';
import '../services/supabase_service.dart';
import '../state/app_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/date_format.dart';

/// Interactive modal sheet displaying active notifications:
/// 1. Stock warnings (critical low stock thresholds)
/// 2. Cloud synchronization status with Supabase
/// 3. Inactivity reminders when 3 or more days have passed without going online.
class NotificationsSheet extends StatelessWidget {
  const NotificationsSheet({
    super.key,
    required this.state,
  });

  final AppState state;

  static void show(BuildContext context, AppState state) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext ctx) => NotificationsSheet(state: state),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isFr = Localizations.localeOf(context).languageCode == 'fr';
    final List<Product> critical = state.criticalProducts;
    final bool isCloudConnected = SupabaseService.instance.isInitialized;
    final int daysSinceOnline = state.daysSinceLastOnline;
    final bool hasInactivityAlert = state.hasInactivityWarning;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Grab handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: AppSpacing.sm),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header title bar
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.xs,
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTint,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(
                      Icons.notifications_active_outlined,
                      size: 20,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.notificationsTitle,
                          style: AppText.sectionTitle.copyWith(fontSize: 16),
                        ),
                        Text(
                          l10n.notificationsSubtitle,
                          style: AppText.caption,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: l10n.close,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Notification content list
            Flexible(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: <Widget>[
                  // 1. Stock warnings
                  _SectionHeader(
                    icon: Icons.warning_amber_rounded,
                    title: l10n.stockAlertHeader,
                    badgeCount: critical.length,
                    badgeColor: critical.isNotEmpty
                        ? AppColors.alert
                        : const Color(0xFF10B981),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (critical.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: AppRadius.controlBorder,
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: Row(
                        children: <Widget>[
                          const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                            color: Color(0xFF15803D),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.allStockNormal,
                              style: AppText.caption.copyWith(
                                color: const Color(0xFF15803D),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...critical.map(
                      (Product p) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: AppRadius.controlBorder,
                            border: Border.all(color: const Color(0xFFFECACA)),
                          ),
                          child: Row(
                            children: <Widget>[
                              const Icon(
                                Icons.error_outline,
                                size: 18,
                                color: Color(0xFFDC2626),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      p.name,
                                      style: AppText.itemTitle.copyWith(
                                        color: const Color(0xFF991B1B),
                                      ),
                                    ),
                                    Text(
                                      isFr
                                          ? 'Stock restant : ${p.stockKg.toStringAsFixed(1)} KG (Seuil min : ${p.minThresholdKg.toStringAsFixed(1)} KG)'
                                          : 'Remaining stock: ${p.stockKg.toStringAsFixed(1)} KG (Min threshold: ${p.minThresholdKg.toStringAsFixed(1)} KG)',
                                      style: AppText.captionSmall.copyWith(
                                        color: const Color(0xFFB91C1C),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  minimumSize: const Size(0, 28),
                                ),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  state.selectSection(AppSection.inventory);
                                },
                                child: Text(
                                  l10n.manageAction,
                                  style: AppText.caption.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: AppSpacing.md),

                  // 2. Online sync status
                  _SectionHeader(
                    icon: Icons.sync,
                    title: l10n.cloudSyncHeader,
                    badgeText: isCloudConnected
                        ? (isFr ? 'Actif' : 'Active')
                        : l10n.statusOffline,
                    badgeColor: isCloudConnected
                        ? const Color(0xFF10B981)
                        : const Color(0xFF64748B),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: isCloudConnected
                          ? const Color(0xFFF0FDF4)
                          : AppColors.chipBackground,
                      borderRadius: AppRadius.controlBorder,
                      border: Border.all(
                        color: isCloudConnected
                            ? const Color(0xFFBBF7D0)
                            : AppColors.border,
                      ),
                    ),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              isCloudConnected
                                  ? Icons.cloud_done_outlined
                                  : Icons.cloud_off_outlined,
                              size: 18,
                              color: isCloudConnected
                                  ? const Color(0xFF15803D)
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    isCloudConnected
                                        ? l10n.cloudConnected
                                        : l10n.cloudDisconnected,
                                    style: AppText.itemTitle.copyWith(
                                      fontSize: 12,
                                      color: isCloudConnected
                                          ? const Color(0xFF15803D)
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    isCloudConnected
                                        ? l10n.cloudAutoSyncActive
                                        : l10n.cloudOfflineNotice,
                                    style: AppText.captionSmall.copyWith(
                                      color: isCloudConnected
                                          ? const Color(0xFF166534)
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          children: <Widget>[
                            Text(
                              l10n.lastSyncTime(formatClockTime(state.lastOnlineTime)),
                              style: AppText.metaMono.copyWith(fontSize: 10),
                            ),
                            InkWell(
                              onTap: () {
                                state.forceCloudSync();
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    const Icon(
                                      Icons.refresh,
                                      size: 13,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      l10n.syncNow,
                                      style: AppText.caption.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // 3. Inactivity reminder (3 days without online sync)
                  _SectionHeader(
                    icon: Icons.alarm_outlined,
                    title: l10n.inactivityHeader,
                    badgeText: hasInactivityAlert
                        ? (isFr ? 'Attention' : 'Warning')
                        : 'OK',
                    badgeColor: hasInactivityAlert
                        ? const Color(0xFFF59E0B)
                        : const Color(0xFF10B981),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: hasInactivityAlert
                          ? const Color(0xFFFFFBEB)
                          : const Color(0xFFF8FAFC),
                      borderRadius: AppRadius.controlBorder,
                      border: Border.all(
                        color: hasInactivityAlert
                            ? const Color(0xFFFDE68A)
                            : AppColors.border,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          hasInactivityAlert
                              ? Icons.warning_rounded
                              : Icons.schedule_outlined,
                          size: 20,
                          color: hasInactivityAlert
                              ? const Color(0xFFD97706)
                              : AppColors.textMuted,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                hasInactivityAlert
                                    ? l10n.inactivityWarning(daysSinceOnline)
                                    : l10n.inactivityHealthy(daysSinceOnline),
                                style: AppText.itemTitle.copyWith(
                                  fontSize: 12,
                                  color: hasInactivityAlert
                                      ? const Color(0xFFB45309)
                                      : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                hasInactivityAlert
                                    ? l10n.inactivityWarningBody
                                    : l10n.inactivityHealthyBody,
                                style: AppText.captionSmall.copyWith(
                                  color: hasInactivityAlert
                                      ? const Color(0xFF92400E)
                                      : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    this.badgeCount,
    this.badgeText,
    required this.badgeColor,
  });

  final IconData icon;
  final String title;
  final int? badgeCount;
  final String? badgeText;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: AppColors.textPrimary),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            title,
            style: AppText.sectionLabel.copyWith(
              color: AppColors.textPrimary,
              fontSize: 11,
            ),
          ),
        ),
        if (badgeCount != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$badgeCount',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        else if (badgeText != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              badgeText!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}
