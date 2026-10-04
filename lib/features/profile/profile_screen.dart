import 'package:flutter/material.dart';

import '../../components/app_button.dart';
import '../../components/section_heading.dart';
import '../../models/audit_entry.dart';
import '../../models/operator_profile.dart';
import '../../state/app_state.dart';
import '../../state/app_state_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'widgets/avatar_picker_sheet.dart';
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

  /// How many sales are recorded in the audit log today.
  static int salesCountOf(List<AuditEntry> entries) => entries
      .where((AuditEntry entry) => entry.type == AuditActionType.sale)
      .length;

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    final OperatorProfile operator = state.operator;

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
          salesCount: salesCountOf(state.auditLog),
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeading(title: 'Account', padding: EdgeInsets.zero),
        const SizedBox(height: AppSpacing.sm),
        ProfileDetailsCard(operator: operator),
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
