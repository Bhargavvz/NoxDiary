import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/gratitude_entry.dart';

/// Provider for all gratitude entries
final gratitudeEntriesProvider =
    StateNotifierProvider<GratitudeEntriesNotifier, AsyncValue<List<GratitudeEntry>>>(
  (ref) => GratitudeEntriesNotifier(),
);

/// Provider for today's gratitude entry
final todayGratitudeProvider = Provider<GratitudeEntry?>((ref) {
  final entries = ref.watch(gratitudeEntriesProvider);
  return entries.when(
    data: (list) {
      final today = DateTime.now();
      try {
        return list.firstWhere(
          (e) =>
              e.date.year == today.year &&
              e.date.month == today.month &&
              e.date.day == today.day,
        );
      } catch (_) {
        return null;
      }
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

/// Provider for gratitude streak
final gratitudeStreakProvider = Provider<int>((ref) {
  final entries = ref.watch(gratitudeEntriesProvider);
  return entries.when(
    data: (list) => _calculateStreak(list),
    loading: () => 0,
    error: (_, __) => 0,
  );
});

int _calculateStreak(List<GratitudeEntry> entries) {
  if (entries.isEmpty) return 0;

  final sortedEntries = List<GratitudeEntry>.from(entries)
    ..sort((a, b) => b.date.compareTo(a.date));

  int streak = 0;
  DateTime checkDate = DateTime.now();

  for (final entry in sortedEntries) {
    final entryDate = DateTime(entry.date.year, entry.date.month, entry.date.day);
    final check = DateTime(checkDate.year, checkDate.month, checkDate.day);

    if (entryDate == check || entryDate == check.subtract(const Duration(days: 1))) {
      if (entry.isCompleted) {
        streak++;
        checkDate = entryDate.subtract(const Duration(days: 1));
      }
    } else if (entryDate.isBefore(check.subtract(const Duration(days: 1)))) {
      break;
    }
  }

  return streak;
}

/// Notifier for managing gratitude entries
class GratitudeEntriesNotifier extends StateNotifier<AsyncValue<List<GratitudeEntry>>> {
  static const String _boxName = 'gratitude_entries';

  GratitudeEntriesNotifier() : super(const AsyncValue.loading()) {
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    try {
      final box = await Hive.openBox<Map>(_boxName);
      final entries = <GratitudeEntry>[];

      for (final key in box.keys) {
        final data = box.get(key);
        if (data != null) {
          entries.add(GratitudeEntry.fromJson(Map<String, dynamic>.from(data)));
        }
      }

      // Sort by date descending
      entries.sort((a, b) => b.date.compareTo(a.date));
      state = AsyncValue.data(entries);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Add or update a gratitude entry
  Future<void> saveEntry(GratitudeEntry entry) async {
    final box = await Hive.openBox<Map>(_boxName);
    await box.put(entry.id, entry.toJson());
    await _loadEntries();
  }

  /// Create a new entry for today
  Future<GratitudeEntry> createTodayEntry() async {
    final now = DateTime.now();
    final entry = GratitudeEntry(
      id: const Uuid().v4(),
      date: DateTime(now.year, now.month, now.day),
      gratitudeItems: [],
      createdAt: now,
      updatedAt: now,
    );
    await saveEntry(entry);
    return entry;
  }

  /// Add an item to an entry
  Future<void> addItem(String entryId, String item) async {
    final entries = state.valueOrNull ?? [];
    final entry = entries.firstWhere((e) => e.id == entryId);
    
    final updatedEntry = entry.copyWith(
      gratitudeItems: [...entry.gratitudeItems, item],
      updatedAt: DateTime.now(),
      isCompleted: entry.gratitudeItems.length >= 2, // 3 items = completed
    );
    
    await saveEntry(updatedEntry);
  }

  /// Remove an item from an entry
  Future<void> removeItem(String entryId, int index) async {
    final entries = state.valueOrNull ?? [];
    final entry = entries.firstWhere((e) => e.id == entryId);
    
    final items = List<String>.from(entry.gratitudeItems);
    if (index >= 0 && index < items.length) {
      items.removeAt(index);
    }
    
    final updatedEntry = entry.copyWith(
      gratitudeItems: items,
      updatedAt: DateTime.now(),
      isCompleted: items.length >= 3,
    );
    
    await saveEntry(updatedEntry);
  }

  /// Update the reflection
  Future<void> updateReflection(String entryId, String reflection) async {
    final entries = state.valueOrNull ?? [];
    final entry = entries.firstWhere((e) => e.id == entryId);
    
    final updatedEntry = entry.copyWith(
      reflection: reflection,
      updatedAt: DateTime.now(),
    );
    
    await saveEntry(updatedEntry);
  }

  /// Delete an entry
  Future<void> deleteEntry(String entryId) async {
    final box = await Hive.openBox<Map>(_boxName);
    await box.delete(entryId);
    await _loadEntries();
  }

  /// Get entries for a specific month
  List<GratitudeEntry> getEntriesForMonth(int year, int month) {
    final entries = state.valueOrNull ?? [];
    return entries.where((e) => e.date.year == year && e.date.month == month).toList();
  }

  /// Get statistics
  GratitudeStats getStats() {
    final entries = state.valueOrNull ?? [];
    final completedEntries = entries.where((e) => e.isCompleted).toList();
    
    return GratitudeStats(
      totalEntries: entries.length,
      completedEntries: completedEntries.length,
      totalItems: entries.fold(0, (sum, e) => sum + e.gratitudeItems.length),
      currentStreak: _calculateStreak(entries),
      longestStreak: _calculateLongestStreak(entries),
    );
  }

  int _calculateLongestStreak(List<GratitudeEntry> entries) {
    if (entries.isEmpty) return 0;

    final completedDates = entries
        .where((e) => e.isCompleted)
        .map((e) => DateTime(e.date.year, e.date.month, e.date.day))
        .toSet()
        .toList()
      ..sort();

    if (completedDates.isEmpty) return 0;

    int longest = 1;
    int current = 1;

    for (int i = 1; i < completedDates.length; i++) {
      final diff = completedDates[i].difference(completedDates[i - 1]).inDays;
      if (diff == 1) {
        current++;
        if (current > longest) longest = current;
      } else {
        current = 1;
      }
    }

    return longest;
  }
}

/// Statistics for gratitude entries
class GratitudeStats {
  final int totalEntries;
  final int completedEntries;
  final int totalItems;
  final int currentStreak;
  final int longestStreak;

  const GratitudeStats({
    required this.totalEntries,
    required this.completedEntries,
    required this.totalItems,
    required this.currentStreak,
    required this.longestStreak,
  });

  double get completionRate =>
      totalEntries > 0 ? completedEntries / totalEntries : 0;
}
