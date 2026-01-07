import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/services/backup_service.dart';

enum BackupProvider { local, googleDrive, firebase, supabase }

enum BackupStatus { idle, backing, restoring, success, error }

// Backup state model
class BackupState {
  final BackupStatus status;
  final List<BackupInfo> localBackups;
  final BackupStats? stats;
  final bool autoBackupEnabled;
  final BackupProvider selectedProvider;
  final DateTime? lastAutoBackup;
  final String? error;
  final double progress;

  const BackupState({
    this.status = BackupStatus.idle,
    this.localBackups = const [],
    this.stats,
    this.autoBackupEnabled = false,
    this.selectedProvider = BackupProvider.local,
    this.lastAutoBackup,
    this.error,
    this.progress = 0,
  });

  bool get isProcessing => 
      status == BackupStatus.backing || status == BackupStatus.restoring;

  BackupState copyWith({
    BackupStatus? status,
    List<BackupInfo>? localBackups,
    BackupStats? stats,
    bool? autoBackupEnabled,
    BackupProvider? selectedProvider,
    DateTime? lastAutoBackup,
    String? error,
    double? progress,
  }) {
    return BackupState(
      status: status ?? this.status,
      localBackups: localBackups ?? this.localBackups,
      stats: stats ?? this.stats,
      autoBackupEnabled: autoBackupEnabled ?? this.autoBackupEnabled,
      selectedProvider: selectedProvider ?? this.selectedProvider,
      lastAutoBackup: lastAutoBackup ?? this.lastAutoBackup,
      error: error,
      progress: progress ?? this.progress,
    );
  }
}

// Backup notifier
class BackupNotifier extends StateNotifier<BackupState> {
  final BackupService _backupService = BackupService.instance;
  late Box<String> _settingsBox;

  BackupNotifier() : super(const BackupState()) {
    _init();
  }

  Future<void> _init() async {
    _settingsBox = await Hive.openBox<String>('backup_settings');
    await _loadSettings();
    await refreshBackupList();
  }

  Future<void> _loadSettings() async {
    final autoBackup = _settingsBox.get('auto_backup_enabled') == 'true';
    final providerStr = _settingsBox.get('backup_provider') ?? 'local';
    final lastBackupStr = _settingsBox.get('last_auto_backup');

    BackupProvider provider;
    switch (providerStr) {
      case 'googleDrive':
        provider = BackupProvider.googleDrive;
        break;
      case 'firebase':
        provider = BackupProvider.firebase;
        break;
      case 'supabase':
        provider = BackupProvider.supabase;
        break;
      default:
        provider = BackupProvider.local;
    }

    state = state.copyWith(
      autoBackupEnabled: autoBackup,
      selectedProvider: provider,
      lastAutoBackup: lastBackupStr != null ? DateTime.tryParse(lastBackupStr) : null,
    );
  }

  Future<void> refreshBackupList() async {
    final backups = await _backupService.getLocalBackups();
    final stats = await _backupService.getBackupStats();
    state = state.copyWith(
      localBackups: backups,
      stats: stats,
    );
  }

  Future<BackupResult> createBackup() async {
    state = state.copyWith(
      status: BackupStatus.backing,
      progress: 0,
      error: null,
    );

    try {
      // Simulate progress
      for (var i = 0; i < 5; i++) {
        await Future.delayed(const Duration(milliseconds: 200));
        state = state.copyWith(progress: (i + 1) / 5);
      }

      final result = await _backupService.createBackup();

      if (result.success) {
        await _settingsBox.put('last_auto_backup', DateTime.now().toIso8601String());
        await refreshBackupList();
        state = state.copyWith(
          status: BackupStatus.success,
          lastAutoBackup: DateTime.now(),
          progress: 1,
        );
      } else {
        state = state.copyWith(
          status: BackupStatus.error,
          error: result.error,
        );
      }

      return result;
    } catch (e) {
      state = state.copyWith(
        status: BackupStatus.error,
        error: e.toString(),
      );
      return BackupResult(success: false, error: e.toString());
    }
  }

  Future<RestoreResult> restoreBackup(String filePath) async {
    state = state.copyWith(
      status: BackupStatus.restoring,
      progress: 0,
      error: null,
    );

    try {
      // Simulate progress
      for (var i = 0; i < 5; i++) {
        await Future.delayed(const Duration(milliseconds: 200));
        state = state.copyWith(progress: (i + 1) / 5);
      }

      final result = await _backupService.restoreBackup(filePath);

      if (result.success) {
        state = state.copyWith(
          status: BackupStatus.success,
          progress: 1,
        );
      } else {
        state = state.copyWith(
          status: BackupStatus.error,
          error: result.error,
        );
      }

      return result;
    } catch (e) {
      state = state.copyWith(
        status: BackupStatus.error,
        error: e.toString(),
      );
      return RestoreResult(success: false, error: e.toString());
    }
  }

  Future<String?> exportAsJson() async {
    state = state.copyWith(
      status: BackupStatus.backing,
      error: null,
    );

    try {
      final path = await _backupService.exportAsJson();
      state = state.copyWith(status: BackupStatus.success);
      return path;
    } catch (e) {
      state = state.copyWith(
        status: BackupStatus.error,
        error: e.toString(),
      );
      return null;
    }
  }

  Future<RestoreResult> importFromJson(String filePath) async {
    state = state.copyWith(
      status: BackupStatus.restoring,
      error: null,
    );

    try {
      final result = await _backupService.importFromJson(filePath);
      
      if (result.success) {
        state = state.copyWith(status: BackupStatus.success);
      } else {
        state = state.copyWith(
          status: BackupStatus.error,
          error: result.error,
        );
      }

      return result;
    } catch (e) {
      state = state.copyWith(
        status: BackupStatus.error,
        error: e.toString(),
      );
      return RestoreResult(success: false, error: e.toString());
    }
  }

  Future<bool> deleteBackup(String filePath) async {
    final success = await _backupService.deleteBackup(filePath);
    if (success) {
      await refreshBackupList();
    }
    return success;
  }

  Future<void> setAutoBackup(bool enabled) async {
    await _settingsBox.put('auto_backup_enabled', enabled.toString());
    state = state.copyWith(autoBackupEnabled: enabled);
  }

  Future<void> setBackupProvider(BackupProvider provider) async {
    String providerStr;
    switch (provider) {
      case BackupProvider.googleDrive:
        providerStr = 'googleDrive';
        break;
      case BackupProvider.firebase:
        providerStr = 'firebase';
        break;
      case BackupProvider.supabase:
        providerStr = 'supabase';
        break;
      default:
        providerStr = 'local';
    }
    await _settingsBox.put('backup_provider', providerStr);
    state = state.copyWith(selectedProvider: provider);
  }

  void resetStatus() {
    state = state.copyWith(
      status: BackupStatus.idle,
      error: null,
      progress: 0,
    );
  }

  /// Check if auto backup should run (e.g., daily)
  Future<void> checkAutoBackup() async {
    if (!state.autoBackupEnabled) return;

    final lastBackup = state.lastAutoBackup;
    if (lastBackup == null) {
      await createBackup();
      return;
    }

    final daysSinceBackup = DateTime.now().difference(lastBackup).inDays;
    if (daysSinceBackup >= 1) {
      await createBackup();
    }
  }
}

// Providers
final backupStateProvider = StateNotifierProvider<BackupNotifier, BackupState>((ref) {
  return BackupNotifier();
});

// Derived providers
final localBackupsProvider = Provider<List<BackupInfo>>((ref) {
  return ref.watch(backupStateProvider).localBackups;
});

final backupStatsProvider = Provider<BackupStats?>((ref) {
  return ref.watch(backupStateProvider).stats;
});

final isBackingUpProvider = Provider<bool>((ref) {
  return ref.watch(backupStateProvider).isProcessing;
});

final backupProgressProvider = Provider<double>((ref) {
  return ref.watch(backupStateProvider).progress;
});

final autoBackupEnabledProvider = Provider<bool>((ref) {
  return ref.watch(backupStateProvider).autoBackupEnabled;
});

final selectedBackupProviderProvider = Provider<BackupProvider>((ref) {
  return ref.watch(backupStateProvider).selectedProvider;
});
