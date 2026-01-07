import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import 'encryption_service.dart';

/// Backup service for encrypted diary data
/// Supports local file export/import and cloud backup preparation
class BackupService {
  BackupService._();
  static final BackupService instance = BackupService._();

  final EncryptionService _encryptionService = EncryptionService.instance;

  /// Create a full encrypted backup of all diary data
  Future<BackupResult> createBackup() async {
    try {
      final timestamp = DateFormat('yyyy-MM-dd_HH-mm-ss').format(DateTime.now());
      final backupData = <String, dynamic>{};

      // Collect all data from Hive boxes
      final diaryBox = await Hive.openBox('diary_entries');
      final tagsBox = await Hive.openBox('tags');
      final settingsBox = await Hive.openBox('settings');
      final streaksBox = await Hive.openBox<String>('streaks');
      final achievementsBox = await Hive.openBox<String>('achievements');

      backupData['diary_entries'] = diaryBox.toMap();
      backupData['tags'] = tagsBox.toMap();
      backupData['settings'] = settingsBox.toMap();
      backupData['streaks'] = streaksBox.toMap();
      backupData['achievements'] = achievementsBox.toMap();
      backupData['backup_timestamp'] = DateTime.now().toIso8601String();
      backupData['app_version'] = '1.0.0';

      // Convert to JSON and encrypt
      final jsonData = jsonEncode(backupData);
      final encryptedData = await _encryptionService.encrypt(jsonData);

      // Save to file
      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/backups');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }

      final backupFile = File('${backupDir.path}/noxdiary_backup_$timestamp.noxbak');
      await backupFile.writeAsString(encryptedData);

      // Calculate backup size
      final sizeBytes = await backupFile.length();
      final entryCount = (backupData['diary_entries'] as Map).length;

      return BackupResult(
        success: true,
        filePath: backupFile.path,
        timestamp: DateTime.now(),
        sizeBytes: sizeBytes,
        entryCount: entryCount,
      );
    } catch (e) {
      debugPrint('Backup failed: $e');
      return BackupResult(
        success: false,
        error: 'Backup failed: $e',
      );
    }
  }

  /// Restore from an encrypted backup file
  Future<RestoreResult> restoreBackup(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return RestoreResult(
          success: false,
          error: 'Backup file not found',
        );
      }

      // Read and decrypt
      final encryptedData = await file.readAsString();
      final jsonData = await _encryptionService.decrypt(encryptedData);
      final backupData = jsonDecode(jsonData) as Map<String, dynamic>;

      // Validate backup structure
      if (!backupData.containsKey('diary_entries') || 
          !backupData.containsKey('backup_timestamp')) {
        return RestoreResult(
          success: false,
          error: 'Invalid backup file format',
        );
      }

      // Restore to Hive boxes
      final diaryBox = await Hive.openBox('diary_entries');
      final tagsBox = await Hive.openBox('tags');
      final settingsBox = await Hive.openBox('settings');
      final streaksBox = await Hive.openBox<String>('streaks');
      final achievementsBox = await Hive.openBox<String>('achievements');

      // Clear existing data and restore
      await diaryBox.clear();
      await tagsBox.clear();

      final diaryEntries = backupData['diary_entries'] as Map<String, dynamic>?;
      if (diaryEntries != null) {
        for (final entry in diaryEntries.entries) {
          await diaryBox.put(entry.key, entry.value);
        }
      }

      final tags = backupData['tags'] as Map<String, dynamic>?;
      if (tags != null) {
        for (final entry in tags.entries) {
          await tagsBox.put(entry.key, entry.value);
        }
      }

      // Restore settings (merge, don't overwrite security settings)
      final settings = backupData['settings'] as Map<String, dynamic>?;
      if (settings != null) {
        for (final entry in settings.entries) {
          // Skip security-related settings
          if (!entry.key.toString().contains('pin') &&
              !entry.key.toString().contains('biometric')) {
            await settingsBox.put(entry.key, entry.value);
          }
        }
      }

      // Restore streaks
      final streaks = backupData['streaks'] as Map<String, dynamic>?;
      if (streaks != null) {
        await streaksBox.clear();
        for (final entry in streaks.entries) {
          await streaksBox.put(entry.key, entry.value as String);
        }
      }

      // Restore achievements
      final achievements = backupData['achievements'] as Map<String, dynamic>?;
      if (achievements != null) {
        await achievementsBox.clear();
        for (final entry in achievements.entries) {
          await achievementsBox.put(entry.key, entry.value as String);
        }
      }

      final entryCount = diaryEntries?.length ?? 0;
      final backupTimestamp = DateTime.parse(backupData['backup_timestamp'] as String);

      return RestoreResult(
        success: true,
        entriesRestored: entryCount,
        backupDate: backupTimestamp,
      );
    } catch (e) {
      debugPrint('Restore failed: $e');
      return RestoreResult(
        success: false,
        error: 'Restore failed: $e',
      );
    }
  }

  /// Export data as JSON (unencrypted, for user export)
  Future<String?> exportAsJson() async {
    try {
      final diaryBox = await Hive.openBox('diary_entries');
      final tagsBox = await Hive.openBox('tags');

      final exportData = {
        'diary_entries': diaryBox.toMap(),
        'tags': tagsBox.toMap(),
        'export_timestamp': DateTime.now().toIso8601String(),
        'format': 'noxdiary_export_v1',
      };

      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyy-MM-dd_HH-mm-ss').format(DateTime.now());
      final exportFile = File('${directory.path}/noxdiary_export_$timestamp.json');
      
      await exportFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(exportData),
      );

      return exportFile.path;
    } catch (e) {
      debugPrint('Export failed: $e');
      return null;
    }
  }

  /// Import from JSON file
  Future<RestoreResult> importFromJson(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return RestoreResult(
          success: false,
          error: 'Import file not found',
        );
      }

      final content = await file.readAsString();
      final data = jsonDecode(content) as Map<String, dynamic>;

      // Validate format
      if (data['format'] != 'noxdiary_export_v1') {
        return RestoreResult(
          success: false,
          error: 'Unsupported import format',
        );
      }

      final diaryBox = await Hive.openBox('diary_entries');
      final tagsBox = await Hive.openBox('tags');

      int importedCount = 0;

      // Import diary entries (merge, don't overwrite)
      final entries = data['diary_entries'] as Map<String, dynamic>?;
      if (entries != null) {
        for (final entry in entries.entries) {
          if (!diaryBox.containsKey(entry.key)) {
            await diaryBox.put(entry.key, entry.value);
            importedCount++;
          }
        }
      }

      // Import tags
      final tags = data['tags'] as Map<String, dynamic>?;
      if (tags != null) {
        for (final entry in tags.entries) {
          if (!tagsBox.containsKey(entry.key)) {
            await tagsBox.put(entry.key, entry.value);
          }
        }
      }

      return RestoreResult(
        success: true,
        entriesRestored: importedCount,
        backupDate: data['export_timestamp'] != null
            ? DateTime.parse(data['export_timestamp'] as String)
            : null,
      );
    } catch (e) {
      debugPrint('Import failed: $e');
      return RestoreResult(
        success: false,
        error: 'Import failed: $e',
      );
    }
  }

  /// Get list of local backup files
  Future<List<BackupInfo>> getLocalBackups() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final backupDir = Directory('${directory.path}/backups');
      
      if (!await backupDir.exists()) {
        return [];
      }

      final files = await backupDir.list().toList();
      final backups = <BackupInfo>[];

      for (final entity in files) {
        if (entity is File && entity.path.endsWith('.noxbak')) {
          final stat = await entity.stat();
          final fileName = entity.path.split('/').last;
          
          // Parse timestamp from filename
          final match = RegExp(r'noxdiary_backup_(\d{4}-\d{2}-\d{2}_\d{2}-\d{2}-\d{2})\.noxbak')
              .firstMatch(fileName);
          DateTime? timestamp;
          if (match != null) {
            final dateStr = match.group(1)!.replaceAll('_', 'T').replaceAll('-', ':');
            timestamp = DateTime.tryParse(dateStr.substring(0, 10) + 'T' + dateStr.substring(11));
          }

          backups.add(BackupInfo(
            filePath: entity.path,
            fileName: fileName,
            sizeBytes: stat.size,
            createdAt: timestamp ?? stat.modified,
          ));
        }
      }

      // Sort by date, newest first
      backups.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return backups;
    } catch (e) {
      debugPrint('Failed to list backups: $e');
      return [];
    }
  }

  /// Delete a local backup
  Future<bool> deleteBackup(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Failed to delete backup: $e');
      return false;
    }
  }

  /// Prepare backup data for cloud upload (returns encrypted bytes)
  Future<Uint8List?> prepareCloudBackup() async {
    try {
      final result = await createBackup();
      if (result.success && result.filePath != null) {
        final file = File(result.filePath!);
        return await file.readAsBytes();
      }
      return null;
    } catch (e) {
      debugPrint('Cloud backup preparation failed: $e');
      return null;
    }
  }

  /// Get backup statistics
  Future<BackupStats> getBackupStats() async {
    final backups = await getLocalBackups();
    
    int totalSize = 0;
    for (final backup in backups) {
      totalSize += backup.sizeBytes;
    }

    return BackupStats(
      backupCount: backups.length,
      totalSizeBytes: totalSize,
      lastBackup: backups.isNotEmpty ? backups.first.createdAt : null,
      oldestBackup: backups.isNotEmpty ? backups.last.createdAt : null,
    );
  }
}

// Data models
class BackupResult {
  final bool success;
  final String? filePath;
  final DateTime? timestamp;
  final int? sizeBytes;
  final int? entryCount;
  final String? error;

  BackupResult({
    required this.success,
    this.filePath,
    this.timestamp,
    this.sizeBytes,
    this.entryCount,
    this.error,
  });
}

class RestoreResult {
  final bool success;
  final int? entriesRestored;
  final DateTime? backupDate;
  final String? error;

  RestoreResult({
    required this.success,
    this.entriesRestored,
    this.backupDate,
    this.error,
  });
}

class BackupInfo {
  final String filePath;
  final String fileName;
  final int sizeBytes;
  final DateTime createdAt;

  BackupInfo({
    required this.filePath,
    required this.fileName,
    required this.sizeBytes,
    required this.createdAt,
  });

  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class BackupStats {
  final int backupCount;
  final int totalSizeBytes;
  final DateTime? lastBackup;
  final DateTime? oldestBackup;

  BackupStats({
    required this.backupCount,
    required this.totalSizeBytes,
    this.lastBackup,
    this.oldestBackup,
  });

  String get formattedTotalSize {
    if (totalSizeBytes < 1024) return '$totalSizeBytes B';
    if (totalSizeBytes < 1024 * 1024) return '${(totalSizeBytes / 1024).toStringAsFixed(1)} KB';
    return '${(totalSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
