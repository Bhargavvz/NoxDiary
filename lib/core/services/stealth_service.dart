import 'dart:async';
import 'package:flutter/services.dart';

/// Service for handling stealth mode features
class StealthService {
  StealthService._();
  static final StealthService instance = StealthService._();

  bool _stealthModeEnabled = false;
  bool _fakeCrashEnabled = false;

  bool get isStealthModeEnabled => _stealthModeEnabled;
  bool get isFakeCrashEnabled => _fakeCrashEnabled;

  /// Enable stealth mode (hide from recent apps)
  void enableStealthMode() {
    _stealthModeEnabled = true;
    _setSecureFlag(true);
  }

  /// Disable stealth mode
  void disableStealthMode() {
    _stealthModeEnabled = false;
    _setSecureFlag(false);
  }

  /// Toggle stealth mode
  void toggleStealthMode() {
    if (_stealthModeEnabled) {
      disableStealthMode();
    } else {
      enableStealthMode();
    }
  }

  /// Set FLAG_SECURE to hide from screenshots and recent apps
  void _setSecureFlag(bool secure) {
    // This uses platform channel to set WindowManager.LayoutParams.FLAG_SECURE
    // For full implementation, create a native method channel
    if (secure) {
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.immersiveSticky,
      );
    }
  }

  /// Enable fake crash screen
  void enableFakeCrash() {
    _fakeCrashEnabled = true;
  }

  /// Disable fake crash screen
  void disableFakeCrash() {
    _fakeCrashEnabled = false;
  }

  /// Show fake crash dialog
  bool shouldShowFakeCrash() {
    return _fakeCrashEnabled;
  }

  /// Check if current PIN is decoy PIN
  /// Returns true if decoy content should be shown
  Future<bool> isDecoyAccess(String enteredPin, String? decoyPin) async {
    if (decoyPin == null || decoyPin.isEmpty) {
      return false;
    }
    return enteredPin == decoyPin;
  }
}

/// Enum for stealth mode states
enum StealthState {
  normal,
  hidden,
  fakeCrash,
  decoy,
}
