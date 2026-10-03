import 'package:flutter/material.dart';

/// Spacing scale used across the app.
///
/// The steps mirror the wireframe's Tailwind spacing utilities so the rhythm
/// of the design survives the translation (`gap-1` = 4, `gap-2` = 8,
/// `gap-3` = 12, `p-4` = 16, …).
abstract final class AppSpacing {
  /// `gap-0.5` — hairline separations.
  static const double xxs = 2;

  /// `gap-1` / `p-1.5` — tight inner spacing.
  static const double xs = 4;

  /// `p-2.5` — icon button padding.
  static const double s6 = 6;

  /// `gap-2` / `py-2` — default gap between controls.
  static const double sm = 8;

  /// `gap-2.5` / `p-3.5` split — used for the metric grid.
  static const double s10 = 10;

  /// `gap-3` / `p-3` — gap between cards.
  static const double md = 12;

  /// `p-3.5` — inner padding of a standard card.
  static const double s14 = 14;

  /// `p-4` / `gap-4` — screen padding and section spacing.
  static const double lg = 16;

  /// `p-5` — roomier surfaces such as modals.
  static const double xl = 20;

  /// `p-6` — generous padding, e.g. empty states.
  static const double xxl = 24;

  /// Large breathing room above the end of a scroll view.
  static const double xxxl = 32;

  /// Standard horizontal padding for screen content (`p-4`).
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: lg);

  /// Default padding inside a card (`p-3.5`).
  static const EdgeInsets cardPadding = EdgeInsets.all(s14);

  /// Height reserved at the bottom of scrollable content so it stays clear of
  /// the bottom navigation bar. The bar is flat in this design — nothing
  /// overhangs it — so the reserve is simply its height plus a small buffer.
  static const double navBarHeight = 62;

  /// Total vertical space the bottom navigation widget occupies.
  static const double navBarTotalHeight = navBarHeight;
}

/// Corner radius tokens, matching the wireframe's `rounded-*` scale.
abstract final class AppRadius {
  /// `rounded-lg`.
  static const double sm = 8;

  /// `rounded-xl` — inputs, small controls.
  static const double md = 12;

  /// `rounded-2xl` — cards and buttons.
  static const double lg = 16;

  /// `rounded-3xl` — modals and the app header tiles.
  static const double xl = 24;

  /// `rounded-full`.
  static const double pill = 999;

  static const BorderRadius cardBorder = BorderRadius.all(Radius.circular(lg));

  static const BorderRadius controlBorder = BorderRadius.all(
    Radius.circular(md),
  );

  static const BorderRadius chipBorder = BorderRadius.all(
    Radius.circular(pill),
  );

  static const BorderRadius sheetBorder = BorderRadius.vertical(
    top: Radius.circular(xl),
  );

  static const BorderRadius modalBorder = BorderRadius.all(
    Radius.circular(xl),
  );
}
