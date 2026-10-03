import 'package:flutter/material.dart';

/// Central colour tokens for Provenderie La Grâce.
///
/// The values mirror the design tokens declared in the Figma wireframe's
/// `@theme` block (`--color-forest`, `--color-amber-accent`, …) plus the
/// Tailwind palette entries that wireframe actually paints with
/// (slate / emerald / amber / red scales).
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Brand — deep forest green (agriculture / livestock feed)
  // ---------------------------------------------------------------------------

  /// `--color-forest` — primary brand and filled buttons.
  static const Color primary = Color(0xFF1B4D3E);

  /// `--color-forest-dark` — pressed and hover states.
  static const Color primaryDark = Color(0xFF12372B);

  /// `--color-forest-light` — lighter brand accent.
  static const Color primaryLight = Color(0xFF2A6F5A);

  /// `--color-forest-50` — subtle brand tint for filled surfaces.
  static const Color primaryTint = Color(0xFFEAF4F1);

  /// `--color-forest-100` — stronger brand tint for icon tiles.
  static const Color primaryTintStrong = Color(0xFFCBE4DC);

  /// Emerald-200 — muted text drawn on top of the brand green header.
  static const Color onPrimaryMuted = Color(0xFFA7F3D0);

  /// Emerald-800 — inset surfaces on the brand header (bell, avatar chip).
  static const Color primarySurface = Color(0xFF065F46);

  // ---------------------------------------------------------------------------
  // Accent — soft amber (warnings, pending actions, highlighted figures)
  // ---------------------------------------------------------------------------

  /// `--color-amber-accent` — brand accent.
  static const Color accent = Color(0xFFF59E0B);

  /// `--color-amber-light` — warning surfaces.
  static const Color accentTint = Color(0xFFFEF3C7);

  /// Amber-300 — accent glyphs drawn on the dark green surfaces.
  static const Color accentBright = Color(0xFFFCD34D);

  /// Amber-700 — readable amber text on light backgrounds.
  static const Color accentText = Color(0xFFB45309);

  /// Amber-50 — faintest amber fill.
  static const Color accentSurface = Color(0xFFFFFBEB);

  // ---------------------------------------------------------------------------
  // Alert — vivid red (critical stock, destructive actions)
  // ---------------------------------------------------------------------------

  /// `--color-alert-red` — critical stock and errors.
  static const Color alert = Color(0xFFEF4444);

  /// Red-600 — the darker stop of the alert gradient.
  static const Color alertDark = Color(0xFFDC2626);

  /// Red-700 — deepest alert shade for borders and pressed states.
  static const Color alertDeep = Color(0xFFB91C1C);

  /// Red-100 — alert badge fill.
  static const Color alertTint = Color(0xFFFEE2E2);

  /// Red-200 — alert badge border.
  static const Color alertBorder = Color(0xFFFECACA);

  /// `--color-alert-bg` — alert surface wash behind critical cards.
  static const Color alertSurface = Color(0xFFFEF2F2);

  // ---------------------------------------------------------------------------
  // Stock health
  // ---------------------------------------------------------------------------

  /// Emerald-600 — healthy stock indicator.
  static const Color success = Color(0xFF059669);

  /// Emerald-700 — healthy stock text on tinted badges.
  static const Color successText = Color(0xFF047857);

  /// Emerald-100 — healthy stock badge fill.
  static const Color successTint = Color(0xFFD1FAE5);

  /// Emerald-200 — healthy stock badge border.
  static const Color successBorder = Color(0xFFA7F3D0);

  /// Blue-700 / blue-50 — informational metric (total stock).
  static const Color info = Color(0xFF1D4ED8);
  static const Color infoTint = Color(0xFFEFF6FF);

  // ---------------------------------------------------------------------------
  // Surfaces and text
  // ---------------------------------------------------------------------------

  /// `--color-slate-bg` — app background.
  static const Color background = Color(0xFFF8FAFC);

  /// Pure white — cards and sheets.
  static const Color surface = Color(0xFFFFFFFF);

  /// Slate-100 — neutral filled controls (secondary buttons, chips).
  static const Color chipBackground = Color(0xFFF1F5F9);

  /// Slate-800 — dark neutral surfaces (active POS pill, dark buttons).
  static const Color darkSurface = Color(0xFF1E293B);

  /// Slate-900 at 70% — modal scrim.
  static const Color scrim = Color(0xB30F172A);

  /// `--color-charcoal` — primary text.
  static const Color textPrimary = Color(0xFF0F172A);

  /// Slate-700 — strong secondary text.
  static const Color textStrong = Color(0xFF334155);

  /// Slate-600 — secondary text.
  static const Color textSecondary = Color(0xFF475569);

  /// Slate-500 — labels and meta text.
  static const Color textSubtle = Color(0xFF64748B);

  /// Slate-400 — hints, disabled labels, muted icons.
  static const Color textMuted = Color(0xFF94A3B8);

  /// Slate-300 — disabled text on grey controls.
  static const Color textDisabled = Color(0xFFCBD5E1);

  /// Slate-200 — hairline borders and dividers.
  static const Color border = Color(0xFFE2E8F0);

  /// Slate-300 — input outlines.
  static const Color borderStrong = Color(0xFFCBD5E1);
}
