import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Font families bundled with the app (see `pubspec.yaml` and
/// `assets/fonts/OFL-*.txt`). Shipping them locally keeps typography identical
/// whether or not the device has a network connection.
abstract final class AppFonts {
  /// Plus Jakarta Sans — the wireframe's `--font-sans`.
  static const String sans = 'PlusJakartaSans';

  /// JetBrains Mono — the wireframe's `--font-mono`, used for every figure.
  static const String mono = 'JetBrainsMono';
}

/// Typography scale for the app.
///
/// Sizes and weights are lifted from the Figma wireframe's Tailwind classes
/// (`text-[10px]`, `text-xs`, `text-base`, `font-extrabold`, …). Because the
/// bundled fonts are *variable*, each style sets an explicit `wght` variation —
/// `fontWeight` alone is not enough to select an instance on every platform.
///
/// Rule of thumb carried over from the wireframe: **sans for prose, mono for
/// numbers** (money, kilograms, quantities, codes, timestamps).
abstract final class AppText {
  // ---------------------------------------------------------------------------
  // Sans — prose
  // ---------------------------------------------------------------------------

  /// Top-level screen title (`text-lg font-extrabold`).
  static const TextStyle screenTitle = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 20,
    height: 1.2,
    fontWeight: FontWeight.w800,
    fontVariations: <FontVariation>[FontVariation('wght', 800)],
    color: AppColors.textPrimary,
  );

  /// Prominent section heading (`text-base font-extrabold`).
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 16,
    height: 1.25,
    fontWeight: FontWeight.w800,
    fontVariations: <FontVariation>[FontVariation('wght', 800)],
    color: AppColors.textPrimary,
  );

  /// Business name in the app header (`text-base font-extrabold`).
  static const TextStyle brand = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 16,
    height: 1.15,
    fontWeight: FontWeight.w800,
    fontVariations: <FontVariation>[FontVariation('wght', 800)],
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );

  /// Date line under the brand (`text-[11px] font-medium`).
  static const TextStyle headerMeta = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    fontVariations: <FontVariation>[FontVariation('wght', 500)],
    color: AppColors.textPrimary,
  );

  /// Uppercase card/section heading (`text-xs font-bold uppercase tracking-wider`).
  static const TextStyle sectionLabel = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 12,
    height: 1.2,
    fontWeight: FontWeight.w700,
    fontVariations: <FontVariation>[FontVariation('wght', 700)],
    letterSpacing: 0.7,
    color: AppColors.textPrimary,
  );

  /// Uppercase metric caption inside a card (`text-[11px] font-semibold uppercase`).
  static const TextStyle metricLabel = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 11,
    height: 1.2,
    fontWeight: FontWeight.w600,
    fontVariations: <FontVariation>[FontVariation('wght', 600)],
    letterSpacing: 0.5,
    color: AppColors.textSubtle,
  );

  /// Modal and large card titles (`text-sm font-extrabold uppercase`).
  static const TextStyle titleMedium = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 14,
    height: 1.25,
    fontWeight: FontWeight.w800,
    fontVariations: <FontVariation>[FontVariation('wght', 800)],
    letterSpacing: 0.3,
    color: AppColors.textPrimary,
  );

  /// Product and list item names (`text-xs font-bold`).
  static const TextStyle itemTitle = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w700,
    fontVariations: <FontVariation>[FontVariation('wght', 700)],
    color: AppColors.textPrimary,
  );

  /// Emphasised names in dense lists, e.g. the audit log (`text-[11px] font-bold`).
  static const TextStyle itemTitleSmall = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 11,
    height: 1.3,
    fontWeight: FontWeight.w700,
    fontVariations: <FontVariation>[FontVariation('wght', 700)],
    color: AppColors.textPrimary,
  );

  /// Default body copy (`text-xs font-medium`).
  static const TextStyle body = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 12,
    height: 1.35,
    fontWeight: FontWeight.w500,
    fontVariations: <FontVariation>[FontVariation('wght', 500)],
    color: AppColors.textSecondary,
  );

  /// Emphasised body copy (`text-xs font-bold`).
  static const TextStyle bodyStrong = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 12,
    height: 1.35,
    fontWeight: FontWeight.w700,
    fontVariations: <FontVariation>[FontVariation('wght', 700)],
    color: AppColors.textPrimary,
  );

  /// Supporting text (`text-[11px] font-medium`).
  static const TextStyle caption = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 11,
    height: 1.3,
    fontWeight: FontWeight.w500,
    fontVariations: <FontVariation>[FontVariation('wght', 500)],
    color: AppColors.textSubtle,
  );

  /// Small supporting text (`text-[10px] font-medium`).
  static const TextStyle captionSmall = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 10,
    height: 1.3,
    fontWeight: FontWeight.w500,
    fontVariations: <FontVariation>[FontVariation('wght', 500)],
    color: AppColors.textSubtle,
  );

  /// Smallest labels, e.g. button sub-captions (`text-[9px]`).
  static const TextStyle micro = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 9,
    height: 1.25,
    fontWeight: FontWeight.w600,
    fontVariations: <FontVariation>[FontVariation('wght', 600)],
    color: AppColors.textSubtle,
  );

  /// Bottom navigation labels (`text-[10px]`).
  static const TextStyle navLabel = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    fontVariations: <FontVariation>[FontVariation('wght', 600)],
    letterSpacing: -0.1,
  );

  /// Standard button label (`text-xs font-bold`).
  static const TextStyle button = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    fontVariations: <FontVariation>[FontVariation('wght', 700)],
    letterSpacing: 0.1,
  );

  /// Full-width primary action label (`text-xs font-extrabold uppercase`).
  static const TextStyle buttonStrong = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 12,
    fontWeight: FontWeight.w800,
    fontVariations: <FontVariation>[FontVariation('wght', 800)],
    letterSpacing: 0.8,
  );

  /// Filter chip label (`text-[11px] font-bold`).
  static const TextStyle chip = TextStyle(
    fontFamily: AppFonts.sans,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    fontVariations: <FontVariation>[FontVariation('wght', 700)],
  );

  // ---------------------------------------------------------------------------
  // Mono — figures
  // ---------------------------------------------------------------------------

  /// Dashboard metric value (`text-base font-extrabold font-mono`).
  static const TextStyle metricValue = TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w800,
    fontVariations: <FontVariation>[FontVariation('wght', 700)],
    letterSpacing: -0.4,
    color: AppColors.textPrimary,
  );

  /// Price row value (`text-sm font-extrabold font-mono`).
  static const TextStyle money = TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 14,
    height: 1.2,
    fontWeight: FontWeight.w800,
    fontVariations: <FontVariation>[FontVariation('wght', 700)],
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );

  /// Inline figure (`text-xs font-bold font-mono`).
  static const TextStyle figure = TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 12,
    height: 1.2,
    fontWeight: FontWeight.w700,
    fontVariations: <FontVariation>[FontVariation('wght', 700)],
    color: AppColors.textPrimary,
  );

  /// Quantity badge text (`text-[11px] font-bold font-mono`).
  static const TextStyle badge = TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 11,
    height: 1.2,
    fontWeight: FontWeight.w700,
    fontVariations: <FontVariation>[FontVariation('wght', 700)],
  );

  /// Meta figures such as product codes and timestamps (`text-[10px] font-mono`).
  static const TextStyle metaMono = TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 10,
    height: 1.2,
    fontWeight: FontWeight.w500,
    fontVariations: <FontVariation>[FontVariation('wght', 500)],
    color: AppColors.textSubtle,
  );

  /// Code chip overlaid on a product thumbnail (`text-[9px] font-mono font-bold`).
  static const TextStyle codeChip = TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 9,
    height: 1.1,
    fontWeight: FontWeight.w700,
    fontVariations: <FontVariation>[FontVariation('wght', 700)],
  );

  /// The "Total to pay" figure in the POS (`text-xl font-black font-mono`).
  static const TextStyle total = TextStyle(
    fontFamily: AppFonts.mono,
    fontSize: 20,
    height: 1.1,
    fontWeight: FontWeight.w800,
    fontVariations: <FontVariation>[FontVariation('wght', 700)],
    letterSpacing: -0.6,
  );

  /// Tabular figures for counters that change in place.
  static const List<FontFeature> tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];
}
