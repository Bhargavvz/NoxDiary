import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/tag.dart';
import '../../../data/datasources/local/tag_local_datasource.dart';
import '../../../data/repositories/tag_repository.dart';

// Tag providers
final tagBoxProvider = Provider<Box<dynamic>>((ref) {
  return Hive.box(AppConstants.boxTags);
});

final tagLocalDataSourceProvider = Provider<TagLocalDataSource>((ref) {
  final box = ref.watch(tagBoxProvider);
  return TagLocalDataSource(box: box);
});

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  final localDataSource = ref.watch(tagLocalDataSourceProvider);
  return TagRepository(localDataSource: localDataSource);
});

final allTagsProvider = FutureProvider<List<Tag>>((ref) async {
  final repository = ref.watch(tagRepositoryProvider);
  return repository.getAllTags();
});

class TagSelector extends ConsumerStatefulWidget {
  final List<Tag> selectedTags;
  final Function(List<Tag>) onTagsChanged;

  const TagSelector({
    super.key,
    required this.selectedTags,
    required this.onTagsChanged,
  });

  @override
  ConsumerState<TagSelector> createState() => _TagSelectorState();
}

class _TagSelectorState extends ConsumerState<TagSelector> {
  final _searchController = TextEditingController();
  final _uuid = const Uuid();
  bool _showCreateButton = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleTag(Tag tag) {
    final newTags = List<Tag>.from(widget.selectedTags);
    
    if (newTags.any((t) => t.id == tag.id)) {
      newTags.removeWhere((t) => t.id == tag.id);
    } else {
      if (newTags.length < AppConstants.maxTagsPerEntry) {
        newTags.add(tag);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Maximum ${AppConstants.maxTagsPerEntry} tags allowed',
            ),
          ),
        );
      }
    }
    
    widget.onTagsChanged(newTags);
  }

  Future<void> _createTag(String name) async {
    final newTag = Tag(
      id: _uuid.v4(),
      name: name,
      color: TagColors.getRandomColor(),
      createdAt: DateTime.now(),
    );

    final repository = ref.read(tagRepositoryProvider);
    await repository.createTag(newTag);
    ref.invalidate(allTagsProvider);

    _toggleTag(newTag);
    _searchController.clear();
    setState(() {
      _showCreateButton = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tagsAsync = ref.watch(allTagsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tags',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        // Search/Create Tag
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search or create tag...',
            prefixIcon: const Icon(Icons.tag, size: 20),
            suffixIcon: _showCreateButton
                ? IconButton(
                    onPressed: () => _createTag(_searchController.text),
                    icon: const Icon(Icons.add_circle),
                  )
                : null,
          ),
          onChanged: (value) {
            setState(() {
              _showCreateButton = value.isNotEmpty;
            });
          },
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              _createTag(value);
            }
          },
        ),
        const SizedBox(height: 16),
        // Selected Tags
        if (widget.selectedTags.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.selectedTags.map((tag) {
              return Chip(
                label: Text(tag.name),
                backgroundColor: tag.colorValue.withOpacity(0.15),
                labelStyle: TextStyle(
                  color: tag.colorValue,
                  fontWeight: FontWeight.w500,
                ),
                deleteIcon: Icon(
                  Icons.close,
                  size: 18,
                  color: tag.colorValue,
                ),
                onDeleted: () => _toggleTag(tag),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
        ],
        // Available Tags
        tagsAsync.when(
          data: (tags) {
            final filteredTags = tags.where((tag) {
              final searchQuery = _searchController.text.toLowerCase();
              final matchesSearch = searchQuery.isEmpty ||
                  tag.name.toLowerCase().contains(searchQuery);
              final notSelected =
                  !widget.selectedTags.any((t) => t.id == tag.id);
              return matchesSearch && notSelected;
            }).toList();

            if (filteredTags.isEmpty && _searchController.text.isEmpty) {
              return Text(
                'No tags yet. Create one above!',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodySmall?.color?.withOpacity(0.6),
                ),
              );
            }

            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: filteredTags.map((tag) {
                return ActionChip(
                  label: Text(tag.name),
                  backgroundColor: tag.colorValue.withOpacity(0.1),
                  labelStyle: TextStyle(
                    color: tag.colorValue.withOpacity(0.8),
                  ),
                  onPressed: () => _toggleTag(tag),
                );
              }).toList(),
            );
          },
          loading: () => const CircularProgressIndicator(),
          error: (error, stack) => Text('Error loading tags: $error'),
        ),
      ],
    );
  }
}
