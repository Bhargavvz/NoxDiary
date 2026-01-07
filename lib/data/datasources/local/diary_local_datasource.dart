import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/encryption_service.dart';
import '../../../domain/entities/diary_entry.dart';
import '../../../domain/entities/mood.dart';
import '../../../domain/entities/tag.dart';
import '../../../domain/entities/media_attachment.dart';

class DiaryLocalDataSource {
  final Box<dynamic> _box;
  final EncryptionService _encryptionService;
  final _uuid = const Uuid();

  DiaryLocalDataSource({
    required Box<dynamic> box,
    required EncryptionService encryptionService,
  })  : _box = box,
        _encryptionService = encryptionService;

  /// Get all entries
  Future<List<DiaryEntry>> getAllEntries() async {
    final entries = <DiaryEntry>[];
    
    for (var key in _box.keys) {
      final data = _box.get(key);
      if (data != null) {
        try {
          final entry = _decryptEntry(data as Map<dynamic, dynamic>);
          entries.add(entry);
        } catch (e) {
          // Skip corrupted entries
          continue;
        }
      }
    }
    
    // Sort by date descending
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  /// Get entry by ID
  Future<DiaryEntry?> getEntryById(String id) async {
    final data = _box.get(id);
    if (data == null) return null;
    
    return _decryptEntry(data as Map<dynamic, dynamic>);
  }

  /// Get entries by date range
  Future<List<DiaryEntry>> getEntriesByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final allEntries = await getAllEntries();
    return allEntries.where((entry) {
      return entry.createdAt.isAfter(start.subtract(const Duration(days: 1))) &&
          entry.createdAt.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  /// Get entries for a specific date
  Future<List<DiaryEntry>> getEntriesForDate(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);
    return getEntriesByDateRange(start, end);
  }

  /// Get entries by mood level
  Future<List<DiaryEntry>> getEntriesByMood(int moodLevel) async {
    final allEntries = await getAllEntries();
    return allEntries.where((entry) => entry.mood?.level == moodLevel).toList();
  }

  /// Get entries by tag
  Future<List<DiaryEntry>> getEntriesByTag(String tagId) async {
    final allEntries = await getAllEntries();
    return allEntries.where((entry) {
      return entry.tags.any((tag) => tag.id == tagId);
    }).toList();
  }

  /// Search entries
  Future<List<DiaryEntry>> searchEntries(String query) async {
    if (query.isEmpty) return [];
    
    final allEntries = await getAllEntries();
    final lowerQuery = query.toLowerCase();
    
    return allEntries.where((entry) {
      return entry.title.toLowerCase().contains(lowerQuery) ||
          entry.plainContent.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Create new entry
  Future<DiaryEntry> createEntry(DiaryEntry entry) async {
    final id = entry.id.isEmpty ? _uuid.v4() : entry.id;
    final now = DateTime.now();
    
    final newEntry = entry.copyWith(
      id: id,
      createdAt: entry.createdAt,
      updatedAt: now,
    );
    
    final encryptedData = _encryptEntry(newEntry);
    await _box.put(id, encryptedData);
    
    return newEntry;
  }

  /// Update entry
  Future<DiaryEntry> updateEntry(DiaryEntry entry) async {
    final updatedEntry = entry.copyWith(
      updatedAt: DateTime.now(),
    );
    
    final encryptedData = _encryptEntry(updatedEntry);
    await _box.put(entry.id, encryptedData);
    
    return updatedEntry;
  }

  /// Delete entry
  Future<void> deleteEntry(String id) async {
    await _box.delete(id);
  }

  /// Delete all entries
  Future<void> deleteAllEntries() async {
    await _box.clear();
  }

  /// Get total entry count
  Future<int> getEntryCount() async {
    return _box.length;
  }

  /// Get entries with pagination
  Future<List<DiaryEntry>> getEntriesPaginated({
    required int page,
    required int pageSize,
  }) async {
    final allEntries = await getAllEntries();
    final start = page * pageSize;
    final end = start + pageSize;
    
    if (start >= allEntries.length) return [];
    
    return allEntries.sublist(
      start,
      end > allEntries.length ? allEntries.length : end,
    );
  }

  /// Get favorite entries
  Future<List<DiaryEntry>> getFavoriteEntries() async {
    final allEntries = await getAllEntries();
    return allEntries.where((entry) => entry.isFavorite).toList();
  }

  /// Toggle favorite
  Future<DiaryEntry> toggleFavorite(String id) async {
    final entry = await getEntryById(id);
    if (entry == null) throw Exception('Entry not found');
    
    return updateEntry(entry.copyWith(isFavorite: !entry.isFavorite));
  }

  /// Get dates with entries (for calendar)
  Future<Set<DateTime>> getDatesWithEntries() async {
    final allEntries = await getAllEntries();
    return allEntries.map((entry) {
      return DateTime(
        entry.createdAt.year,
        entry.createdAt.month,
        entry.createdAt.day,
      );
    }).toSet();
  }

  /// Get mood data for date range (for analytics)
  Future<Map<DateTime, int>> getMoodDataForRange(
    DateTime start,
    DateTime end,
  ) async {
    final entries = await getEntriesByDateRange(start, end);
    final moodData = <DateTime, int>{};
    
    for (var entry in entries) {
      if (entry.mood != null) {
        final date = DateTime(
          entry.createdAt.year,
          entry.createdAt.month,
          entry.createdAt.day,
        );
        moodData[date] = entry.mood!.level;
      }
    }
    
    return moodData;
  }

  // Private methods for encryption
  Map<String, dynamic> _encryptEntry(DiaryEntry entry) {
    return {
      'id': entry.id,
      'title': _encryptionService.encryptText(entry.title),
      'content': _encryptionService.encryptText(entry.content),
      'plainContent': _encryptionService.encryptText(entry.plainContent),
      'createdAt': entry.createdAt.toIso8601String(),
      'updatedAt': entry.updatedAt.toIso8601String(),
      'mood': entry.mood?.toJson(),
      'tags': entry.tags.map((t) => t.toJson()).toList(),
      'mediaAttachments': entry.mediaAttachments.map((m) => m.toJson()).toList(),
      'isFavorite': entry.isFavorite,
      'isEncrypted': true,
      'backgroundColor': entry.backgroundColor,
      'location': entry.location != null 
          ? _encryptionService.encryptText(entry.location!) 
          : null,
      'weather': entry.weather,
    };
  }

  DiaryEntry _decryptEntry(Map<dynamic, dynamic> data) {
    final map = Map<String, dynamic>.from(data);
    
    return DiaryEntry(
      id: map['id'] as String,
      title: _encryptionService.decryptText(map['title'] as String),
      content: _encryptionService.decryptText(map['content'] as String),
      plainContent: _encryptionService.decryptText(map['plainContent'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      mood: map['mood'] != null
          ? Mood.fromJson(Map<String, dynamic>.from(map['mood']))
          : null,
      tags: (map['tags'] as List<dynamic>?)
              ?.map((t) => Tag.fromJson(Map<String, dynamic>.from(t)))
              .toList() ??
          [],
      mediaAttachments: (map['mediaAttachments'] as List<dynamic>?)
              ?.map((m) => MediaAttachment.fromJson(Map<String, dynamic>.from(m)))
              .toList() ??
          [],
      isFavorite: map['isFavorite'] as bool? ?? false,
      isEncrypted: map['isEncrypted'] as bool? ?? true,
      backgroundColor: map['backgroundColor'] as int?,
      location: map['location'] != null
          ? _encryptionService.decryptText(map['location'] as String)
          : null,
      weather: map['weather'] as String?,
    );
  }
}

