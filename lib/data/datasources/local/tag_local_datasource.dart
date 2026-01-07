import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/tag.dart';

class TagLocalDataSource {
  final Box<dynamic> _box;
  final _uuid = const Uuid();

  TagLocalDataSource({required Box<dynamic> box}) : _box = box;

  /// Get all tags
  Future<List<Tag>> getAllTags() async {
    final tags = <Tag>[];
    
    for (var key in _box.keys) {
      final data = _box.get(key);
      if (data != null) {
        try {
          final tag = Tag.fromJson(Map<String, dynamic>.from(data as Map));
          tags.add(tag);
        } catch (e) {
          continue;
        }
      }
    }
    
    tags.sort((a, b) => a.name.compareTo(b.name));
    return tags;
  }

  /// Get tag by ID
  Future<Tag?> getTagById(String id) async {
    final data = _box.get(id);
    if (data == null) return null;
    
    return Tag.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// Get tag by name
  Future<Tag?> getTagByName(String name) async {
    final allTags = await getAllTags();
    try {
      return allTags.firstWhere(
        (tag) => tag.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Create tag
  Future<Tag> createTag(Tag tag) async {
    final id = tag.id.isEmpty ? _uuid.v4() : tag.id;
    
    final newTag = Tag(
      id: id,
      name: tag.name,
      color: tag.color,
      createdAt: DateTime.now(),
    );
    
    await _box.put(id, newTag.toJson());
    return newTag;
  }

  /// Update tag
  Future<Tag> updateTag(Tag tag) async {
    await _box.put(tag.id, tag.toJson());
    return tag;
  }

  /// Delete tag
  Future<void> deleteTag(String id) async {
    await _box.delete(id);
  }

  /// Search tags
  Future<List<Tag>> searchTags(String query) async {
    if (query.isEmpty) return getAllTags();
    
    final allTags = await getAllTags();
    final lowerQuery = query.toLowerCase();
    
    return allTags.where((tag) {
      return tag.name.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Initialize default tags
  Future<void> initializeDefaultTags(List<String> defaultTagNames) async {
    if (_box.isNotEmpty) return; // Don't reinitialize if tags exist
    
    for (var name in defaultTagNames) {
      await createTag(Tag(
        id: '',
        name: name,
        color: TagColors.getRandomColor(),
        createdAt: DateTime.now(),
      ));
    }
  }

  /// Get tag count
  Future<int> getTagCount() async {
    return _box.length;
  }

  /// Delete all tags
  Future<void> deleteAllTags() async {
    await _box.clear();
  }
}
