import 'package:flutter/material.dart';

/// Spacing, radius and elevation tokens shared across the app.
///
/// Using a fixed scale keeps rhythm consistent between screens.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Standard horizontal padding for screen content.
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(horizontal: 16);

  /// Height reserved at the bottom of scrollable content so it is not hidden
  /// behind the floating bottom navigation bar.
  static const double navBarHeight = 76;

  /// Portion of the centre button that rises above the bar.
  static const double navBarOverhang = 32;

  /// Total vertical space the bottom navigation widget occupies.
  static const double navBarTotalHeight = navBarHeight + navBarOverhang;
}

/// Corner radius tokens.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double pill = 999;

  static const BorderRadius cardBorder = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius chipBorder = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius sheetBorder = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
}
