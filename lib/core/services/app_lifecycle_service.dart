import 'package:flutter/widgets.dart';

import 'secure_storage_service.dart';

/// Service for managing app lifecycle and auto-lock functionality
class AppLifecycleService with WidgetsBindingObserver {
  AppLifecycleService._();
  static final AppLifecycleService instance = AppLifecycleService._();

  bool _isInitialized = false;
  bool _shouldLock = false;
  DateTime? _pausedTime;
  VoidCallback? _onLockRequired;

  /// Initialize the lifecycle service
  void initialize({VoidCallback? onLockRequired}) {
    if (_isInitialized) return;
    
    _onLockRequired = onLockRequired;
    WidgetsBinding.instance.addObserver(this);
    _isInitialized = true;
  }

  /// Dispose the lifecycle service
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _isInitialized = false;
  }

  /// Update the lock callback
  void setOnLockRequired(VoidCallback? callback) {
    _onLockRequired = callback;
  }

  /// Check if app should be locked when resumed
  bool get shouldLock => _shouldLock;

  /// Reset the lock flag
  void resetLockFlag() {
    _shouldLock = false;
  }

  /// Mark app as actively used (reset timeout)
  Future<void> markActive() async {
    await SecureStorageService.instance.setLastActiveTime();
    _shouldLock = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
        _onAppPaused();
        break;
      case AppLifecycleState.resumed:
        _onAppResumed();
        break;
      case AppLifecycleState.inactive:
        // App is transitioning (e.g., receiving a call)
        break;
      case AppLifecycleState.detached:
        // App is being terminated
        break;
      case AppLifecycleState.hidden:
        // App is hidden (desktop/web)
        break;
    }
  }

  void _onAppPaused() {
    _pausedTime = DateTime.now();
    // Save last active time when app goes to background
    SecureStorageService.instance.setLastActiveTime();
  }

  Future<void> _onAppResumed() async {
    if (_pausedTime == null) return;

    final timeoutMinutes = await SecureStorageService.instance.getAutoLockTimeout();
    final now = DateTime.now();
    final pausedDuration = now.difference(_pausedTime!);

    // Check if we exceeded the timeout
    if (pausedDuration.inMinutes >= timeoutMinutes) {
      _shouldLock = true;
      _onLockRequired?.call();
    }

    _pausedTime = null;
  }

  /// Check if we should lock based on last active time
  /// This is useful when app starts from scratch
  Future<bool> shouldLockOnStart() async {
    final lastActiveTime = await SecureStorageService.instance.getLastActiveTime();
    if (lastActiveTime == null) return false;

    final timeoutMinutes = await SecureStorageService.instance.getAutoLockTimeout();
    final now = DateTime.now();
    final inactiveDuration = now.difference(lastActiveTime);

    return inactiveDuration.inMinutes >= timeoutMinutes;
  }
}

/// Enum for auto-lock timeout options
enum AutoLockTimeout {
  immediate(0, 'Immediately'),
  oneMinute(1, '1 minute'),
  fiveMinutes(5, '5 minutes'),
  fifteenMinutes(15, '15 minutes'),
  thirtyMinutes(30, '30 minutes'),
  oneHour(60, '1 hour'),
  never(-1, 'Never');

  final int minutes;
  final String label;

  const AutoLockTimeout(this.minutes, this.label);

  static AutoLockTimeout fromMinutes(int minutes) {
    return AutoLockTimeout.values.firstWhere(
      (t) => t.minutes == minutes,
      orElse: () => AutoLockTimeout.oneMinute,
    );
  }
}
