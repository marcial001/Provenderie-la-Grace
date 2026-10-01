import 'package:flutter/material.dart';

import '../navigation/app_section.dart';
import '../theme/app_colors.dart';
import 'bottom_nav_bar.dart';

/// Wraps every screen with the shared background and the global bottom nav bar.
///
/// On wide viewports (for example the Flutter web preview on a desktop) the
/// content is centred in a phone-sized column so the mobile layout stays
/// faithful to the 390 x 844 target.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.current,
    required this.onSelect,
    required this.child,
  });

  final AppSection current;
  final ValueChanged<AppSection> onSelect;
  final Widget child;

  /// Width below which the layout is considered a real phone screen.
  static const double _phoneMaxWidth = 420;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool isWide = width > 520;

    final Widget scaffold = Scaffold(
      backgroundColor: AppColors.background,
      body: child,
      bottomNavigationBar: AppBottomNavBar(current: current, onSelect: onSelect),
    );

    if (!isWide) {
      return scaffold;
    }

    return ColoredBox(
      color: AppColors.chipBackground,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _phoneMaxWidth),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: DecoratedBox(
              decoration: const BoxDecoration(color: AppColors.background),
              child: scaffold,
            ),
          ),
        ),
      ),
    );
  }
}
