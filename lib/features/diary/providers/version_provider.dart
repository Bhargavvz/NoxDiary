import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/entry_version.dart';
import '../../../domain/entities/diary_entry.dart';
import '../../../core/constants/app_constants.dart';

/// Provider for version history of a specific entry
final versionHistoryProvider = StateNotifierProvider.family<
    VersionHistoryNotifier, AsyncValue<List<EntryVersion>>, String>(
  (ref, entryId) => VersionHistoryNotifier(entryId),
);

/// Notifier for managing version history
class VersionHistoryNotifier extends StateNotifier<AsyncValue<List<EntryVersion>>> {
  final String entryId;
  static const String _versionsBoxName = 'entry_versions';

  VersionHistoryNotifier(this.entryId) : super(const AsyncValue.loading()) {
    _loadVersions();
  }

  Future<void> _loadVersions() async {
    try {
      final versions = await getVersionHistory();
      state = AsyncValue.data(versions);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Get all versions for this entry
  Future<List<EntryVersion>> getVersionHistory() async {
    final box = await Hive.openBox<Map>(_versionsBoxName);
    final versions = <EntryVersion>[];

    for (final key in box.keys) {
      final data = box.get(key);
      if (data != null) {
        final version = EntryVersion.fromJson(Map<String, dynamic>.from(data));
        if (version.entryId == entryId) {
          versions.add(version);
        }
      }
    }

    // Sort by version number descending (newest first)
    versions.sort((a, b) => b.versionNumber.compareTo(a.versionNumber));
    return versions;
  }

  /// Save a new version of the entry
  Future<EntryVersion> saveVersion(DiaryEntry entry, {String? changeDescription}) async {
    final box = await Hive.openBox<Map>(_versionsBoxName);
    
    // Get the latest version number
    final existingVersions = await getVersionHistory();
    final latestVersionNumber = existingVersions.isEmpty 
        ? 0 
        : existingVersions.first.versionNumber;

    final version = EntryVersion(
      id: const Uuid().v4(),
      entryId: entry.id,
      title: entry.title,
      content: entry.content,
      plainContent: entry.plainContent,
      savedAt: DateTime.now(),
      versionNumber: latestVersionNumber + 1,
      changeDescription: changeDescription,
    );

    await box.put(version.id, version.toJson());
    
    // Refresh state
    await _loadVersions();
    
    return version;
  }

  /// Restore a specific version
  Future<void> restoreVersion(EntryVersion version) async {
    // First, get the current entry and save it as a new version
    final diaryBox = await Hive.openBox<Map>(AppConstants.boxDiaryEntries);
    final entryData = diaryBox.get(entryId);
    
    if (entryData != null) {
      final currentEntry = DiaryEntry.fromJson(Map<String, dynamic>.from(entryData));
      
      // Save current state as a new version before restoring
      await saveVersion(currentEntry, changeDescription: 'Auto-saved before restore');

      // Update the entry with the restored version's content
      final restoredEntry = currentEntry.copyWith(
        title: version.title,
        content: version.content,
        plainContent: version.plainContent,
        updatedAt: DateTime.now(),
      );

      await diaryBox.put(entryId, restoredEntry.toJson());
      
      // Save the restored state as a new version
      await saveVersion(restoredEntry, changeDescription: 'Restored from v${version.versionNumber}');
    }
  }

  /// Delete old versions (keep only the last N versions)
  Future<void> pruneVersions({int keepCount = 50}) async {
    final box = await Hive.openBox<Map>(_versionsBoxName);
    final versions = await getVersionHistory();

    if (versions.length > keepCount) {
      final versionsToDelete = versions.sublist(keepCount);
      for (final version in versionsToDelete) {
        await box.delete(version.id);
      }
      await _loadVersions();
    }
  }

  /// Delete all versions for this entry
  Future<void> deleteAllVersions() async {
    final box = await Hive.openBox<Map>(_versionsBoxName);
    final versions = await getVersionHistory();

    for (final version in versions) {
      await box.delete(version.id);
    }
    
    state = const AsyncValue.data([]);
  }
}

/// Helper function to save a version when an entry is updated
Future<void> saveEntryVersion(DiaryEntry entry, {String? changeDescription}) async {
  final box = await Hive.openBox<Map>('entry_versions');
  
  // Count existing versions for this entry
  int versionCount = 0;
  for (final key in box.keys) {
    final data = box.get(key);
    if (data != null && data['entryId'] == entry.id) {
      versionCount++;
    }
  }

  final version = EntryVersion(
    id: const Uuid().v4(),
    entryId: entry.id,
    title: entry.title,
    content: entry.content,
    plainContent: entry.plainContent,
    savedAt: DateTime.now(),
    versionNumber: versionCount + 1,
    changeDescription: changeDescription,
  );

  await box.put(version.id, version.toJson());
}
