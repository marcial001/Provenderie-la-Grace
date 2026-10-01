import 'package:flutter/material.dart';

import '../../../components/avatar_circle.dart';
import '../../../models/avatar_preset.dart';
import '../../../models/operator_profile.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/date_format.dart';

/// Dashboard header: business name, today's date and the operator avatar.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.operator, required this.date});

  final OperatorProfile operator;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final AvatarPreset preset =
        kAvatarPresets[operator.avatarIndex % kAvatarPresets.length];

    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Provenderie La Grâce', style: AppText.screenTitle),
              const SizedBox(height: 2),
              Text(formatLongDate(date), style: AppText.caption),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Column(
          children: <Widget>[
            AvatarCircle(
              preset: preset,
              size: 46,
              showStatus: true,
              isOnline: operator.isOnline,
            ),
            const SizedBox(height: 4),
            Text(
              operator.role,
              style: AppText.label.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ],
    );
  }
}
