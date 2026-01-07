import '../../domain/entities/tag.dart';
import '../datasources/local/tag_local_datasource.dart';

class TagRepository {
  final TagLocalDataSource _localDataSource;

  TagRepository({required TagLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  Future<List<Tag>> getAllTags() {
    return _localDataSource.getAllTags();
  }

  Future<Tag?> getTagById(String id) {
    return _localDataSource.getTagById(id);
  }

  Future<Tag?> getTagByName(String name) {
    return _localDataSource.getTagByName(name);
  }

  Future<Tag> createTag(Tag tag) {
    return _localDataSource.createTag(tag);
  }

  Future<Tag> updateTag(Tag tag) {
    return _localDataSource.updateTag(tag);
  }

  Future<void> deleteTag(String id) {
    return _localDataSource.deleteTag(id);
  }

  Future<List<Tag>> searchTags(String query) {
    return _localDataSource.searchTags(query);
  }

  Future<void> initializeDefaultTags(List<String> defaultTagNames) {
    return _localDataSource.initializeDefaultTags(defaultTagNames);
  }

  Future<int> getTagCount() {
    return _localDataSource.getTagCount();
  }

  Future<void> deleteAllTags() {
    return _localDataSource.deleteAllTags();
  }
}
