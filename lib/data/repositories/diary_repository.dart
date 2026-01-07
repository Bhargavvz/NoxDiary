import '../../domain/entities/diary_entry.dart';
import '../datasources/local/diary_local_datasource.dart';

class DiaryRepository {
  final DiaryLocalDataSource _localDataSource;

  DiaryRepository({required DiaryLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  Future<List<DiaryEntry>> getAllEntries() {
    return _localDataSource.getAllEntries();
  }

  Future<DiaryEntry?> getEntryById(String id) {
    return _localDataSource.getEntryById(id);
  }

  Future<List<DiaryEntry>> getEntriesByDateRange(DateTime start, DateTime end) {
    return _localDataSource.getEntriesByDateRange(start, end);
  }

  Future<List<DiaryEntry>> getEntriesForDate(DateTime date) {
    return _localDataSource.getEntriesForDate(date);
  }

  Future<List<DiaryEntry>> getEntriesByMood(int moodLevel) {
    return _localDataSource.getEntriesByMood(moodLevel);
  }

  Future<List<DiaryEntry>> getEntriesByTag(String tagId) {
    return _localDataSource.getEntriesByTag(tagId);
  }

  Future<List<DiaryEntry>> searchEntries(String query) {
    return _localDataSource.searchEntries(query);
  }

  Future<DiaryEntry> createEntry(DiaryEntry entry) {
    return _localDataSource.createEntry(entry);
  }

  Future<DiaryEntry> updateEntry(DiaryEntry entry) {
    return _localDataSource.updateEntry(entry);
  }

  Future<void> deleteEntry(String id) {
    return _localDataSource.deleteEntry(id);
  }

  Future<void> deleteAllEntries() {
    return _localDataSource.deleteAllEntries();
  }

  Future<int> getEntryCount() {
    return _localDataSource.getEntryCount();
  }

  Future<List<DiaryEntry>> getEntriesPaginated({
    required int page,
    required int pageSize,
  }) {
    return _localDataSource.getEntriesPaginated(page: page, pageSize: pageSize);
  }

  Future<List<DiaryEntry>> getFavoriteEntries() {
    return _localDataSource.getFavoriteEntries();
  }

  Future<DiaryEntry> toggleFavorite(String id) {
    return _localDataSource.toggleFavorite(id);
  }

  Future<Set<DateTime>> getDatesWithEntries() {
    return _localDataSource.getDatesWithEntries();
  }

  Future<Map<DateTime, int>> getMoodDataForRange(DateTime start, DateTime end) {
    return _localDataSource.getMoodDataForRange(start, end);
  }
}
