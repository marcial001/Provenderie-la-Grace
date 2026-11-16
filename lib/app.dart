import 'package:flutter/material.dart';

import 'components/app_scaffold.dart';
import 'features/auth/login_screen.dart';
import 'state/app_state.dart';
import 'state/app_state_scope.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

/// Disables Android stretch overscroll globally and enforces clean clamping physics.
class NoStretchScrollBehavior extends MaterialScrollBehavior {
  const NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const ClampingScrollPhysics();
  }
}

/// Root of the application.
///
/// Owns the single [AppState] instance (the wireframe keeps its state in the
/// root component too) and publishes it through [AppStateScope]. On viewports
/// wider than a phone the shell is centred in a fixed-width column so the
/// 390 × 844 layout stays intact, which is also what makes the web build usable
/// for design review.
class ProvenderieApp extends StatefulWidget {
  const ProvenderieApp({
    super.key,
    this.state,
    this.initialLoggedIn,
  });

  /// Injected state, useful in tests; a fresh [AppState] is created otherwise.
  final AppState? state;

  /// Whether the app boots directly into authenticated mode.
  final bool? initialLoggedIn;

  /// Width of the centred phone column on wide viewports.
  static const double phoneWidth = 420;

  /// Viewport width above which the phone column is centred.
  static const double wideViewportBreakpoint = 520;

  @override
  State<ProvenderieApp> createState() => _ProvenderieAppState();
}

class _ProvenderieAppState extends State<ProvenderieApp> {
  late final AppState _state = widget.state ??
      AppState(
        isAuthenticated: widget.initialLoggedIn ?? false,
      );
  late final bool _ownsState = widget.state == null;

  @override
  void initState() {
    super.initState();
    if (_ownsState) {
      _state.initFromDatabase();
    }
  }

  @override
  void dispose() {
    if (_ownsState) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _state,
      child: MaterialApp(
        title: 'Provenderie La Grâce',
        debugShowCheckedModeBanner: false,
        scrollBehavior: const NoStretchScrollBehavior(),
        theme: AppTheme.light(),
        builder: (BuildContext context, Widget? child) {
          if (child == null) {
            return const SizedBox.shrink();
          }
          return ColoredBox(
            color: AppColors.chipBackground,
            child: Center(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  if (constraints.maxWidth <=
                      ProvenderieApp.wideViewportBreakpoint) {
                    return child;
                  }
                  return ClipRect(
                    child: SizedBox(
                      width: ProvenderieApp.phoneWidth,
                      height: constraints.maxHeight,
                      child: child,
                    ),
                  );
                },
              ),
            ),
          );
        },
        home: const _AppRootView(),
      ),
    );
  }
}

class _AppRootView extends StatelessWidget {
  const _AppRootView();

  @override
  Widget build(BuildContext context) {
    final AppState state = AppStateScope.of(context);
    if (!state.isAuthenticated) {
      return const LoginScreen();
    }
    return const AppScaffold();
  }
}
