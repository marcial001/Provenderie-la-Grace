import 'package:flutter/material.dart';

/// One of the selectable profile avatars.
///
/// The avatar is "changeable" on the Profile screen; rather than shipping image
/// assets, the app offers a curated set of coloured, icon-bearing avatars that
/// render identically everywhere and need no network access.
@immutable
class AvatarPreset {
  const AvatarPreset({
    required this.background,
    required this.foreground,
    required this.icon,
    required this.name,
  });

  final Color background;
  final Color foreground;
  final IconData icon;

  /// Human-readable name, shown in the avatar picker.
  final String name;
}

/// The full set of avatars the operator can cycle through.
const List<AvatarPreset> kAvatarPresets = <AvatarPreset>[
  AvatarPreset(
    name: 'Forest',
    background: Color(0xFFDCFCE7),
    foreground: Color(0xFF166534),
    icon: Icons.agriculture_outlined,
  ),
  AvatarPreset(
    name: 'Amber',
    background: Color(0xFFFEF3C7),
    foreground: Color(0xFFB45309),
    icon: Icons.storefront_outlined,
  ),
  AvatarPreset(
    name: 'Slate',
    background: Color(0xFFE2E8F0),
    foreground: Color(0xFF334155),
    icon: Icons.inventory_2_outlined,
  ),
  AvatarPreset(
    name: 'Clay',
    background: Color(0xFFFEE2E2),
    foreground: Color(0xFFB91C1C),
    icon: Icons.local_shipping_outlined,
  ),
  AvatarPreset(
    name: 'Teal',
    background: Color(0xFFCFFAFE),
    foreground: Color(0xFF0E7490),
    icon: Icons.point_of_sale_outlined,
  ),
  AvatarPreset(
    name: 'Indigo',
    background: Color(0xFFE0E7FF),
    foreground: Color(0xFF3730A3),
    icon: Icons.badge_outlined,
  ),
];
