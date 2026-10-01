import 'package:flutter/material.dart';

/// Central colour tokens for Provenderie La Grâce.
///
/// Values are taken verbatim from the client brief so the whole app stays
/// consistent and high-contrast for shop-floor use.
abstract final class AppColors {
  /// Deep forest green — brand primary (agriculture / livestock feed).
  static const Color primary = Color(0xFF1B4D3E);

  /// Slightly darker shade of the primary, used for pressed states.
  static const Color primaryDark = Color(0xFF143A2F);

  /// A light tint of the primary, used for subtle filled surfaces.
  static const Color primaryTint = Color(0xFFE7F0EC);

  /// Soft amber — secondary / warnings / pending actions.
  static const Color accent = Color(0xFFF59E0B);

  /// Light tint of the accent for warning surfaces.
  static const Color accentTint = Color(0xFFFEF3C7);

  /// Vivid red — low inventory / alerts.
  static const Color alert = Color(0xFFEF4444);

  /// Light tint of the alert colour for low-stock cards.
  static const Color alertTint = Color(0xFFFEE2E2);

  /// Slate light — app background.
  static const Color background = Color(0xFFF8FAFC);

  /// Pure white — cards and surfaces.
  static const Color surface = Color(0xFFFFFFFF);

  /// Dark charcoal — primary text, high readability.
  static const Color textPrimary = Color(0xFF0F172A);

  /// Muted slate — secondary text.
  static const Color textSecondary = Color(0xFF475569);

  /// Light slate — hints, disabled labels, iconography.
  static const Color textMuted = Color(0xFF94A3B8);

  /// Hairline borders and dividers.
  static const Color border = Color(0xFFE2E8F0);

  /// Positive / in-stock green indicator.
  static const Color success = Color(0xFF16A34A);

  /// Light tint of success for badges.
  static const Color successTint = Color(0xFFDCFCE7);

  /// Neutral chip background.
  static const Color chipBackground = Color(0xFFF1F5F9);
}
