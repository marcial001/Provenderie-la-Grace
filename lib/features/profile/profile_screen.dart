import 'package:flutter/material.dart';

import '../../components/section_header.dart';
import '../../data/mock_data.dart';
import '../../models/avatar_preset.dart';
import '../../models/operator_profile.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import 'widgets/avatar_picker_sheet.dart';
import 'widgets/profile_details_card.dart';
import 'widgets/profile_header.dart';
import 'widgets/todays_sales_card.dart';

/// Screen 5 — Profile.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.profile = MockData.operator});

  final OperatorProfile profile;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late int _avatarIndex = widget.profile.avatarIndex;
  late bool _isOnline = widget.profile.isOnline;

  AvatarPreset get _preset =>
      kAvatarPresets[_avatarIndex % kAvatarPresets.length];

  Future<void> _changeAvatar() async {
    final int? index = await AvatarPickerSheet.show(
      context,
      selectedIndex: _avatarIndex,
    );
    if (index == null || !mounted) return;
    setState(() => _avatarIndex = index);
  }

  Future<void> _logout() async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardBorder),
        title: const Text('Log out', style: AppText.sectionTitle),
        content: Text(
          'End this session for ${widget.profile.name}?',
          style: AppText.body.copyWith(color: AppColors.textSecondary),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    messenger.showSnackBar(
      SnackBar(content: Text('Signed out · ${widget.profile.name}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.navBarOverhang + AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Profile', style: AppText.screenTitle),
            const SizedBox(height: AppSpacing.xxl),
            ProfileHeader(
              preset: _preset,
              name: widget.profile.name,
              role: widget.profile.role,
              isOnline: _isOnline,
              onEditAvatar: _changeAvatar,
            ),
            const SizedBox(height: AppSpacing.xxl),
            TodaysSalesCard(amountXaf: widget.profile.salesTodayXaf),
            const SizedBox(height: AppSpacing.xxl),
            const SectionHeader(title: 'Account'),
            ProfileDetailsCard(
              role: widget.profile.role,
              phone: widget.profile.phone,
              isOnline: _isOnline,
            ),
            const SizedBox(height: AppSpacing.xxl),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _logout,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.alert,
                  side: BorderSide(
                    color: AppColors.alert.withValues(alpha: 0.5),
                  ),
                ),
                icon: const Icon(Icons.logout, size: 19),
                label: const Text('Log out'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
