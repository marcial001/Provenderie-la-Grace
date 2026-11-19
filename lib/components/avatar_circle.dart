import 'package:flutter/material.dart';

import '../models/avatar_preset.dart';
import '../theme/app_colors.dart';

/// The operator's avatar, drawn from the curated preset list.
///
/// Avatars are icon-and-colour pairs rather than photos, so they render
/// identically offline and never fail to load. The wireframe frames the avatar
/// with a thick brand-green ring, kept here.
class AvatarCircle extends StatelessWidget {
  const AvatarCircle({
    super.key,
    required this.presetIndex,
    this.size = 40,
    this.showRing = true,
    this.isOnline,
  });

  /// Index into [kAvatarPresets]; falls back to the first preset.
  final int presetIndex;

  final double size;

  /// Draws the brand-green ring around the avatar.
  final bool showRing;

  /// When non-null, draws a small online/offline dot on the avatar.
  final bool? isOnline;

  @override
  Widget build(BuildContext context) {
    final AvatarPreset preset = presetIndex >= 0 &&
            presetIndex < kAvatarPresets.length
        ? kAvatarPresets[presetIndex]
        : kAvatarPresets.first;

    final Widget avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: preset.background,
        shape: BoxShape.circle,
        border: showRing
            ? Border.all(color: AppColors.primary, width: size * 0.07)
            : null,
      ),
      alignment: Alignment.center,
      child: Icon(
        preset.icon,
        size: size * 0.48,
        color: preset.foreground,
      ),
    );

    if (isOnline == null) {
      return avatar;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        avatar,
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: size * 0.28,
            height: size * 0.28,
            decoration: BoxDecoration(
              color: isOnline!
                  ? const Color(0xFF10B981)
                  : const Color(0xFFEF4444),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surface, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
