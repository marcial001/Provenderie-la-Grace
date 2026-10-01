import 'package:flutter/material.dart';

import '../models/avatar_preset.dart';
import '../theme/app_colors.dart';

/// Circular avatar built from an [AvatarPreset], with an optional online dot.
class AvatarCircle extends StatelessWidget {
  const AvatarCircle({
    super.key,
    required this.preset,
    this.size = 44,
    this.showStatus = false,
    this.isOnline = true,
    this.onTap,
  });

  final AvatarPreset preset;
  final double size;

  /// Whether to draw the online/offline indicator dot.
  final bool showStatus;
  final bool isOnline;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final double dotSize = size * 0.30;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: preset.background,
                shape: BoxShape.circle,
                border: Border.all(
                  color: preset.foreground.withValues(alpha: 0.25),
                ),
              ),
              child: Icon(
                preset.icon,
                size: size * 0.48,
                color: preset.foreground,
              ),
            ),
            if (showStatus)
              Positioned(
                right: -1,
                bottom: -1,
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: isOnline ? AppColors.success : AppColors.textMuted,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
