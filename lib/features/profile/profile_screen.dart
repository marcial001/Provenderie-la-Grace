import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../components/app_button.dart';
import '../../components/section_heading.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/audit_entry.dart';
import '../../models/operator_profile.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../users/users_management_screen.dart';
import 'widgets/app_settings_card.dart';
import 'widgets/avatar_picker_sheet.dart';
import 'widgets/cash_shift_closure_dialog.dart';
import 'widgets/profile_details_card.dart';
import 'widgets/profile_header.dart';
import 'widgets/todays_sales_card.dart';

/// Profile — the signed-in operator's account.
///
/// Keeps the client's original profile content (changeable avatar, name, role,
/// telephone, online/offline state, today's sales and sign-out) presented in the
/// wireframe's card styling. The same facts are also reachable from the header
/// avatar, which opens the profile dialog.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  /// Opens the avatar picker and applies the chosen preset.
  Future<void> _pickAvatar(BuildContext context, AppState state) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetBorder),
      builder: (BuildContext sheetContext) => AvatarPickerSheet(
        selectedIndex: state.operator.avatarIndex,
        onSelected: state.setAvatarIndex,
      ),
    );
  }

  /// Today's takings as read from the audit log: how many sales were rung up,
  /// and the combined weight they moved in kilograms. Both figures come from
  /// one source, so the card can never disagree with the log printed under it
  /// on the Reports tab.
  static (int count, double kg) salesToday(List<AuditEntry> entries) {
    int count = 0;
    double kg = 0;
    for (final AuditEntry entry in entries) {
      if (entry.type != AuditActionType.sale) {
        continue;
      }
      count++;
      kg += entry.quantityKg ?? 0;
    }
    return (count, kg);
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final OperatorProfile operator = state.operator;
    final (int salesCount, double soldKg) = salesToday(state.auditLog);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      children: <Widget>[
        ProfileHeader(
          operator: operator,
          onChangeAvatar: () => _pickAvatar(context, state),
        ),
        const SizedBox(height: AppSpacing.md),
        TodaysSalesCard(
          metrics: state.metrics,
          salesCount: salesCount,
          soldKg: soldKg,
          isSalesVisible: state.isSalesVisible,
          onToggleSalesVisibility: state.toggleSalesVisibility,
        ),
        const SizedBox(height: AppSpacing.lg),
        SectionHeading(title: l10n.accountSection, padding: EdgeInsets.zero),
        const SizedBox(height: AppSpacing.sm),
        ProfileDetailsCard(operator: operator),
        const SizedBox(height: AppSpacing.lg),
        SectionHeading(title: l10n.settingsSection, padding: EdgeInsets.zero),
        const SizedBox(height: AppSpacing.sm),
        const AppSettingsCard(),
        if (state.isCashier) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.shiftClosure,
            variant: AppButtonVariant.primary,
            icon: Icons.point_of_sale,
            onPressed: () => CashShiftClosureDialog.show(
              context: context,
              theoreticalSalesXaf: operator.salesTodayXaf,
            ),
          ),
        ] else ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Gestion des utilisateurs',
            variant: AppButtonVariant.secondary,
            icon: Icons.manage_accounts_outlined,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const UsersManagementScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Sauvegarde des données (JSON)',
            variant: AppButtonVariant.secondary,
            icon: Icons.cloud_download_outlined,
            onPressed: () => _showBackupDialog(context, state),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.logOut,
          variant: AppButtonVariant.dark,
          icon: Icons.logout,
          onPressed: state.requestLogOut,
        ),
      ],
    );
  }

  void _showBackupDialog(BuildContext context, AppState state) {
    final String backupJson = state.exportDataBackup();
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Row(
          children: <Widget>[
            Icon(Icons.save_alt, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Sauvegarde complète'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('• ${state.products.length} produits en catalogue'),
            Text('• ${state.users.length} comptes utilisateurs'),
            Text('• ${state.cashShifts.length} rapports de clôture'),
            Text('• ${state.auditLog.length} entrées d\'historique'),
            const SizedBox(height: 12),
            const Text(
              'La sauvegarde contient toutes vos données au format standard JSON. '
              'Vous pouvez la copier pour archivage ou restauration d\'urgence.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Fermer'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('Copier JSON'),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: backupJson));
              Navigator.of(dialogContext).pop();
              state.showToast('Sauvegarde JSON copiée dans le presse-papier !');
            },
          ),
        ],
      ),
    );
  }
}
