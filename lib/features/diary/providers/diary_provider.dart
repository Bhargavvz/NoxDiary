import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/encryption_service.dart';
import '../../../data/datasources/local/diary_local_datasource.dart';
import '../../../data/repositories/diary_repository.dart';
import '../../../domain/entities/diary_entry.dart';

// Diary box provider
final diaryBoxProvider = Provider<Box<dynamic>>((ref) {
  return Hive.box(AppConstants.boxDiaryEntries);
});

// Diary local data source provider
final diaryLocalDataSourceProvider = Provider<DiaryLocalDataSource>((ref) {
  final box = ref.watch(diaryBoxProvider);
  return DiaryLocalDataSource(
    box: box,
    encryptionService: EncryptionService.instance,
  );
});

// Diary repository provider
final diaryRepositoryProvider = Provider<DiaryRepository>((ref) {
  final localDataSource = ref.watch(diaryLocalDataSourceProvider);
  return DiaryRepository(localDataSource: localDataSource);
});

// All entries provider
final allEntriesProvider = FutureProvider<List<DiaryEntry>>((ref) async {
  final repository = ref.watch(diaryRepositoryProvider);
  return repository.getAllEntries();
});

// Entry by ID provider
final entryByIdProvider = FutureProvider.family<DiaryEntry?, String>((ref, id) async {
  final repository = ref.watch(diaryRepositoryProvider);
  return repository.getEntryById(id);
});

// Entries for date provider
final entriesForDateProvider = FutureProvider.family<List<DiaryEntry>, DateTime>((ref, date) async {
  final repository = ref.watch(diaryRepositoryProvider);
  return repository.getEntriesForDate(date);
});

// Search entries provider
final searchEntriesProvider = FutureProvider.family<List<DiaryEntry>, String>((ref, query) async {
  final repository = ref.watch(diaryRepositoryProvider);
  return repository.searchEntries(query);
});

// Favorite entries provider
final favoriteEntriesProvider = FutureProvider<List<DiaryEntry>>((ref) async {
  final repository = ref.watch(diaryRepositoryProvider);
  return repository.getFavoriteEntries();
});

// Entry count provider
final entryCountProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(diaryRepositoryProvider);
  return repository.getEntryCount();
});

// Dates with entries provider (for calendar)
final datesWithEntriesProvider = FutureProvider<Set<DateTime>>((ref) async {
  final repository = ref.watch(diaryRepositoryProvider);
  return repository.getDatesWithEntries();
});

// Mood data provider
final moodDataProvider = FutureProvider.family<Map<DateTime, int>, DateTimeRange>((ref, range) async {
  final repository = ref.watch(diaryRepositoryProvider);
  return repository.getMoodDataForRange(range.start, range.end);
});

// Diary notifier for mutations
class DiaryNotifier extends StateNotifier<AsyncValue<List<DiaryEntry>>> {
  final DiaryRepository _repository;
  final Ref _ref;

  DiaryNotifier(this._repository, this._ref) : super(const AsyncValue.loading()) {
    loadEntries();
  }

  Future<void> loadEntries() async {
    state = const AsyncValue.loading();
    try {
      final entries = await _repository.getAllEntries();
      state = AsyncValue.data(entries);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<DiaryEntry> createEntry(DiaryEntry entry) async {
    final newEntry = await _repository.createEntry(entry);
    await loadEntries();
    _ref.invalidate(entryCountProvider);
    _ref.invalidate(datesWithEntriesProvider);
    return newEntry;
  }

  Future<DiaryEntry> updateEntry(DiaryEntry entry) async {
    final updatedEntry = await _repository.updateEntry(entry);
    await loadEntries();
    return updatedEntry;
  }

  Future<void> deleteEntry(String id) async {
    await _repository.deleteEntry(id);
    await loadEntries();
    _ref.invalidate(entryCountProvider);
    _ref.invalidate(datesWithEntriesProvider);
  }

  Future<DiaryEntry> toggleFavorite(String id) async {
    final entry = await _repository.toggleFavorite(id);
    await loadEntries();
    _ref.invalidate(favoriteEntriesProvider);
    return entry;
  }
}

final diaryNotifierProvider = StateNotifierProvider<DiaryNotifier, AsyncValue<List<DiaryEntry>>>((ref) {
  final repository = ref.watch(diaryRepositoryProvider);
  return DiaryNotifier(repository, ref);
});

// Selected date provider for calendar
final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

// Current entry being edited provider
final currentEntryProvider = StateProvider<DiaryEntry?>((ref) => null);
