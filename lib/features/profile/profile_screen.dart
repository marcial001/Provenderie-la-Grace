import 'package:flutter/material.dart';

import '../../components/app_button.dart';
import '../../components/section_heading.dart';
import '../../models/audit_entry.dart';
import '../../models/operator_profile.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../modals/manager_pin_dialog.dart';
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
        const SectionHeading(title: 'Account', padding: EdgeInsets.zero),
        const SizedBox(height: AppSpacing.sm),
        ProfileDetailsCard(operator: operator),
        if (state.isCashier) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Clôture de Caisse (Fin de shift)',
            variant: AppButtonVariant.primary,
            icon: Icons.point_of_sale,
            onPressed: () => CashShiftClosureDialog.show(
              context: context,
              theoreticalSalesXaf: operator.salesTodayXaf,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Passer en mode Gérant',
            variant: AppButtonVariant.secondary,
            icon: Icons.admin_panel_settings_outlined,
            onPressed: () => ManagerPinDialog.show(
              context: context,
              title: 'Basculer vers Gérant',
              reason:
                  'Entrez le code PIN Gérant (1234) pour activer les fonctions administrateur.',
              onAuthorized: () => state.setRole('Manager'),
            ),
          ),
        ] else ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Basculer en mode Caissier',
            variant: AppButtonVariant.secondary,
            icon: Icons.badge_outlined,
            onPressed: () => state.setRole('Cashier'),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: operator.isOnline ? 'Set status to offline' : 'Set status to online',
          variant: AppButtonVariant.secondary,
          icon: operator.isOnline
              ? Icons.cloud_off_outlined
              : Icons.cloud_done_outlined,
          onPressed: state.toggleOnline,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: 'Log out',
          variant: AppButtonVariant.dark,
          icon: Icons.logout,
          onPressed: state.requestLogOut,
        ),
      ],
    );
  }
}
