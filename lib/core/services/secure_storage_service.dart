import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';

class SecureStorageService {
  SecureStorageService._();
  static final SecureStorageService instance = SecureStorageService._();

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;
  }

  // PIN Management
  Future<void> setPin(String pin) async {
    await _storage.write(key: AppConstants.keyUserPin, value: pin);
    await _storage.write(key: AppConstants.keyPinSetup, value: 'true');
  }

  Future<String?> getPin() async {
    return await _storage.read(key: AppConstants.keyUserPin);
  }

  Future<bool> isPinSetup() async {
    final value = await _storage.read(key: AppConstants.keyPinSetup);
    return value == 'true';
  }

  Future<void> removePin() async {
    await _storage.delete(key: AppConstants.keyUserPin);
    await _storage.delete(key: AppConstants.keyPinSetup);
  }

  // Biometric Settings
  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(
      key: AppConstants.keyBiometricEnabled,
      value: enabled.toString(),
    );
  }

  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(key: AppConstants.keyBiometricEnabled);
    return value == 'true';
  }

  // Decoy PIN
  Future<void> setDecoyPin(String pin) async {
    await _storage.write(key: AppConstants.keyDecoyPin, value: pin);
  }

  Future<String?> getDecoyPin() async {
    return await _storage.read(key: AppConstants.keyDecoyPin);
  }

  Future<void> removeDecoyPin() async {
    await _storage.delete(key: AppConstants.keyDecoyPin);
  }

  // Stealth Mode
  Future<void> setStealthMode(bool enabled) async {
    await _storage.write(
      key: AppConstants.keyStealthMode,
      value: enabled.toString(),
    );
  }

  Future<bool> isStealthModeEnabled() async {
    final value = await _storage.read(key: AppConstants.keyStealthMode);
    return value == 'true';
  }

  // Generic secure storage operations
  Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  Future<String?> read(String key) async {
    return await _storage.read(key: key);
  }

  Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  Future<bool> containsKey(String key) async {
    return await _storage.containsKey(key: key);
  }

  Future<Map<String, String>> readAll() async {
    return await _storage.readAll();
  }

  Future<void> deleteAll() async {
    await _storage.deleteAll();
  }

  // Check if it's first launch
  Future<bool> isFirstLaunch() async {
    final value = await _storage.read(key: AppConstants.keyFirstLaunch);
    return value == null;
  }

  Future<void> setFirstLaunchComplete() async {
    await _storage.write(key: AppConstants.keyFirstLaunch, value: 'false');
  }

  // Onboarding
  Future<bool> isOnboardingComplete() async {
    final value = await _storage.read(key: AppConstants.keyOnboardingComplete);
    return value == 'true';
  }

  Future<void> setOnboardingComplete() async {
    await _storage.write(key: AppConstants.keyOnboardingComplete, value: 'true');
  }

  // Auth Method (PIN or Pattern)
  Future<void> setAuthMethod(String method) async {
    await _storage.write(key: AppConstants.keyAuthMethod, value: method);
  }

  Future<String> getAuthMethod() async {
    final value = await _storage.read(key: AppConstants.keyAuthMethod);
    return value ?? 'pin'; // Default to PIN
  }

  // Pattern Management
  Future<void> setPattern(String patternHash) async {
    await _storage.write(key: AppConstants.keyUserPattern, value: patternHash);
    await _storage.write(key: AppConstants.keyPinSetup, value: 'true');
    await setAuthMethod('pattern');
  }

  Future<String?> getPattern() async {
    return await _storage.read(key: AppConstants.keyUserPattern);
  }

  Future<void> removePattern() async {
    await _storage.delete(key: AppConstants.keyUserPattern);
  }

  // Decoy Pattern
  Future<void> setDecoyPattern(String patternHash) async {
    await _storage.write(key: AppConstants.keyDecoyPattern, value: patternHash);
  }

  Future<String?> getDecoyPattern() async {
    return await _storage.read(key: AppConstants.keyDecoyPattern);
  }

  Future<void> removeDecoyPattern() async {
    await _storage.delete(key: AppConstants.keyDecoyPattern);
  }

  // Auto-Lock Timeout
  Future<void> setAutoLockTimeout(int minutes) async {
    await _storage.write(
      key: AppConstants.keyAutoLockTimeout,
      value: minutes.toString(),
    );
  }

  Future<int> getAutoLockTimeout() async {
    final value = await _storage.read(key: AppConstants.keyAutoLockTimeout);
    return value != null ? int.tryParse(value) ?? 1 : 1; // Default 1 minute
  }

  // Last Active Time tracking
  Future<void> setLastActiveTime() async {
    await _storage.write(
      key: AppConstants.keyLastActiveTime,
      value: DateTime.now().millisecondsSinceEpoch.toString(),
    );
  }

  Future<DateTime?> getLastActiveTime() async {
    final value = await _storage.read(key: AppConstants.keyLastActiveTime);
    if (value == null) return null;
    final timestamp = int.tryParse(value);
    if (timestamp == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }
}

