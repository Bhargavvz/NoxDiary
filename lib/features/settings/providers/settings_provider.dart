import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/constants/app_constants.dart';

// Settings model
class AppSettings {
  final ThemeMode themeMode;
  final bool useAmoledDark;
  final String fontFamily;
  final bool reminderEnabled;
  final TimeOfDay? reminderTime;
  final bool stealthModeEnabled;
  final bool biometricEnabled;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.useAmoledDark = false,
    this.fontFamily = 'Poppins',
    this.reminderEnabled = false,
    this.reminderTime,
    this.stealthModeEnabled = false,
    this.biometricEnabled = false,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? useAmoledDark,
    String? fontFamily,
    bool? reminderEnabled,
    TimeOfDay? reminderTime,
    bool? stealthModeEnabled,
    bool? biometricEnabled,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      useAmoledDark: useAmoledDark ?? this.useAmoledDark,
      fontFamily: fontFamily ?? this.fontFamily,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      stealthModeEnabled: stealthModeEnabled ?? this.stealthModeEnabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
    );
  }
}

// Settings notifier
class SettingsNotifier extends StateNotifier<AppSettings> {
  final Box<dynamic> _box;

  SettingsNotifier(this._box) : super(const AppSettings()) {
    _loadSettings();
  }

  void _loadSettings() {
    final themeModeIndex = _box.get(AppConstants.keyThemeMode, defaultValue: 0);
    final useAmoled = _box.get(AppConstants.keyAmoledDark, defaultValue: false);
    final fontFamily = _box.get(AppConstants.keyFontFamily, defaultValue: 'Poppins');
    final reminderEnabled = _box.get(AppConstants.keyReminderEnabled, defaultValue: false);
    final reminderTimeStr = _box.get(AppConstants.keyReminderTime);

    TimeOfDay? reminderTime;
    if (reminderTimeStr != null) {
      final parts = reminderTimeStr.split(':');
      if (parts.length == 2) {
        reminderTime = TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      }
    }

    state = AppSettings(
      themeMode: ThemeMode.values[themeModeIndex],
      useAmoledDark: useAmoled,
      fontFamily: fontFamily,
      reminderEnabled: reminderEnabled,
      reminderTime: reminderTime,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _box.put(AppConstants.keyThemeMode, mode.index);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setAmoledDark(bool value) async {
    await _box.put(AppConstants.keyAmoledDark, value);
    state = state.copyWith(useAmoledDark: value);
  }

  Future<void> setFontFamily(String fontFamily) async {
    await _box.put(AppConstants.keyFontFamily, fontFamily);
    state = state.copyWith(fontFamily: fontFamily);
  }

  Future<void> setReminderEnabled(bool enabled) async {
    await _box.put(AppConstants.keyReminderEnabled, enabled);
    state = state.copyWith(reminderEnabled: enabled);
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    final timeStr = '${time.hour}:${time.minute}';
    await _box.put(AppConstants.keyReminderTime, timeStr);
    state = state.copyWith(reminderTime: time);
  }

  Future<void> setStealthModeEnabled(bool enabled) async {
    await _box.put(AppConstants.keyStealthMode, enabled);
    state = state.copyWith(stealthModeEnabled: enabled);
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _box.put(AppConstants.keyBiometricEnabled, enabled);
    state = state.copyWith(biometricEnabled: enabled);
  }
}

// Settings provider
final settingsBoxProvider = Provider<Box<dynamic>>((ref) {
  return Hive.box(AppConstants.boxSettings);
});

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final box = ref.watch(settingsBoxProvider);
  return SettingsNotifier(box);
});

// Alias for backwards compatibility
final settingsNotifierProvider = settingsProvider;

// Available fonts
final availableFontsProvider = Provider<List<String>>((ref) {
  return [
    'Poppins',
    'PlayfairDisplay',
    'Caveat',
  ];
});
