import 'package:flutter/material.dart';

import 'app_state.dart';

/// Makes the [AppState] available to the widget tree and rebuilds dependents
/// whenever it changes.
///
/// A thin `InheritedNotifier` wrapper is all that is needed here — it keeps the
/// app free of third-party state-management packages while still giving every
/// screen a single, watchable source of truth.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  /// Returns the nearest [AppState] and subscribes the calling widget to it.
  static AppState of(BuildContext context) {
    final AppStateScope? scope =
        context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(
      scope != null,
      'AppStateScope.of() was called from a context without an AppStateScope '
      'above it. Wrap the app in an AppStateScope.',
    );
    return scope!.notifier!;
  }
}
