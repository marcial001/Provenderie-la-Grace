import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Automatic connectivity monitoring and background cloud synchronization trigger.
///
/// Automatically detects when the phone loses or restores network connectivity,
/// updates operator online/offline status, and triggers automatic synchronization
/// with Supabase Cloud whenever connectivity is restored.
class ConnectivityService {
  ConnectivityService._();
  static final ConnectivityService instance = ConnectivityService._();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _periodicTimer;

  bool _isOnline = true;
  void Function(bool isOnline)? _onStatusChanged;
  Future<void> Function()? _onAutoSyncTriggered;

  /// Whether device currently has active internet connectivity.
  bool get isOnline => _isOnline;

  /// Initializes connectivity listeners and periodic reachability checks.
  Future<void> initialize({
    required void Function(bool isOnline) onStatusChanged,
    required Future<void> Function() onAutoSyncTriggered,
  }) async {
    _onStatusChanged = onStatusChanged;
    _onAutoSyncTriggered = onAutoSyncTriggered;

    // Check initial connectivity
    await checkConnectivity();

    // Listen to real-time network interface transitions (WiFi, Cellular, None)
    try {
      _subscription = _connectivity.onConnectivityChanged.listen(
        (List<ConnectivityResult> results) async {
          final bool hasInterface = results.any(
            (ConnectivityResult r) => r != ConnectivityResult.none,
          );
          if (!hasInterface) {
            _updateStatus(false);
          } else {
            await checkConnectivity();
          }
        },
      );
    } catch (e) {
      debugPrint('Connectivity stream listen exception: $e');
    }

    // Periodic heartbeat check every 30 seconds to catch silent disconnects / reconnects
    _periodicTimer?.cancel();
    _periodicTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) async => checkConnectivity(),
    );
  }

  /// Verifies true internet reachability.
  Future<bool> checkConnectivity() async {
    try {
      final List<ConnectivityResult> results =
          await _connectivity.checkConnectivity();
      final bool hasInterface = results.any(
        (ConnectivityResult r) => r != ConnectivityResult.none,
      );

      if (!hasInterface) {
        _updateStatus(false);
        return false;
      }

      // Check real internet DNS / host reachability
      final List<InternetAddress> lookup = await InternetAddress.lookup(
        'wpsuqsmbqwcpcfhsprjl.supabase.co',
      ).timeout(const Duration(seconds: 3));

      final bool reachable =
          lookup.isNotEmpty && lookup[0].rawAddress.isNotEmpty;
      _updateStatus(reachable);
      return reachable;
    } catch (_) {
      // Offline or network error
      _updateStatus(false);
      return false;
    }
  }

  void _updateStatus(bool newStatus) {
    final bool previous = _isOnline;
    _isOnline = newStatus;
    _onStatusChanged?.call(newStatus);

    // If transitioned from offline to online, trigger automatic sync!
    if (!previous && newStatus) {
      debugPrint('Internet connection restored. Triggering auto-sync...');
      _onAutoSyncTriggered?.call();
    }
  }

  /// Overrides online state for testing or mock environments.
  void setOnlineForTesting(bool online) {
    _updateStatus(online);
  }

  void dispose() {
    _subscription?.cancel();
    _periodicTimer?.cancel();
  }
}
