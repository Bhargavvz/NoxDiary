import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/diary_entry.dart';
import '../../../domain/entities/mood.dart';
import '../../../domain/entities/tag.dart';
import '../providers/diary_provider.dart';
import '../widgets/mood_selector.dart';
import '../widgets/tag_selector.dart';
import '../widgets/rich_text_editor.dart';
import '../widgets/background_selector.dart';

class DiaryEditorScreen extends ConsumerStatefulWidget {
  final String? entryId;
  final DateTime? selectedDate;

  const DiaryEditorScreen({
    super.key,
    this.entryId,
    this.selectedDate,
  });

  @override
  ConsumerState<DiaryEditorScreen> createState() => _DiaryEditorScreenState();
}

class _DiaryEditorScreenState extends ConsumerState<DiaryEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _uuid = const Uuid();

  Mood? _selectedMood;
  List<Tag> _selectedTags = [];
  int? _backgroundColor;
  bool _isLoading = false;
  bool _hasChanges = false;
  DiaryEntry? _existingEntry;

  @override
  void initState() {
    super.initState();
    _loadExistingEntry();
  }

  Future<void> _loadExistingEntry() async {
    if (widget.entryId != null) {
      final entry = await ref
          .read(diaryRepositoryProvider)
          .getEntryById(widget.entryId!);
      
      if (entry != null && mounted) {
        setState(() {
          _existingEntry = entry;
          _titleController.text = entry.title;
          _contentController.text = entry.plainContent;
          _selectedMood = entry.mood;
          _selectedTags = List.from(entry.tags);
          _backgroundColor = entry.backgroundColor;
        });
      }
    }
  }

  void _onTitleChanged(String value) {
    setState(() {
      _hasChanges = true;
    });
  }

  void _onContentChanged(String value) {
    setState(() {
      _hasChanges = true;
    });
  }

  void _onMoodSelected(Mood mood) {
    setState(() {
      _selectedMood = mood;
      _hasChanges = true;
    });
  }

  void _onTagsChanged(List<Tag> tags) {
    setState(() {
      _selectedTags = tags;
      _hasChanges = true;
    });
  }

  void _onBackgroundSelected(int? color) {
    setState(() {
      _backgroundColor = color;
      _hasChanges = true;
    });
  }

  Future<void> _saveEntry() async {
    if (_titleController.text.isEmpty && _contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a title or content')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final now = DateTime.now();
      final entry = DiaryEntry(
        id: _existingEntry?.id ?? _uuid.v4(),
        title: _titleController.text,
        content: _contentController.text,
        plainContent: _contentController.text,
        createdAt: _existingEntry?.createdAt ?? widget.selectedDate ?? now,
        updatedAt: now,
        mood: _selectedMood,
        tags: _selectedTags,
        backgroundColor: _backgroundColor,
        isFavorite: _existingEntry?.isFavorite ?? false,
      );

      if (_existingEntry != null) {
        await ref.read(diaryNotifierProvider.notifier).updateEntry(entry);
      } else {
        await ref.read(diaryNotifierProvider.notifier).createEntry(entry);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _existingEntry != null
                  ? 'Entry updated successfully'
                  : 'Entry saved successfully',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving entry: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text(
          'You have unsaved changes. Are you sure you want to discard them?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.mic_outlined),
              title: const Text('Voice Recording'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRouter.voiceRecording);
              },
            ),
            ListTile(
              leading: const Icon(Icons.image_outlined),
              title: const Text('Add Image'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement image picker
              },
            ),
            ListTile(
              leading: const Icon(Icons.brush_outlined),
              title: const Text('Draw'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRouter.drawing);
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_on_outlined),
              title: const Text('Add Location'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement location
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Calculate if we need dark text on light background
    Color? effectiveBackgroundColor;
    bool useDarkText = false;
    
    if (_backgroundColor != null) {
      final bgColor = Color(_backgroundColor!);
      effectiveBackgroundColor = bgColor.withOpacity(isDark ? 0.3 : 1.0);
      // Calculate luminance - if background is light, use dark text
      final luminance = bgColor.computeLuminance();
      useDarkText = luminance > 0.5;
    }

    // Text colors based on background
    final textColor = useDarkText && _backgroundColor != null
        ? Colors.black87
        : (isDark ? Colors.white : Colors.black87);
    final hintColor = useDarkText && _backgroundColor != null
        ? Colors.black38
        : theme.hintColor;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: effectiveBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: textColor,
          leading: IconButton(
            onPressed: () async {
              if (await _onWillPop()) {
                Navigator.pop(context);
              }
            },
            icon: Icon(Icons.close, color: textColor),
          ),
          actions: [
            // Background selector
            IconButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  builder: (context) => BackgroundSelector(
                    selectedColor: _backgroundColor,
                    onColorSelected: (color) {
                      _onBackgroundSelected(color);
                      Navigator.pop(context);
                    },
                  ),
                );
              },
              icon: Icon(Icons.palette_outlined, color: textColor),
            ),
            // More options
            IconButton(
              onPressed: _showMoreOptions,
              icon: Icon(Icons.add_circle_outline, color: textColor),
            ),
            // Save button
            TextButton(
              onPressed: _isLoading ? null : _saveEntry,
              child: _isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: textColor,
                      ),
                    )
                  : Text('Save', style: TextStyle(color: textColor)),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mood selector
              MoodSelector(
                selectedMood: _selectedMood,
                onMoodSelected: _onMoodSelected,
              ),
              const SizedBox(height: 24),
              // Title input
              TextField(
                controller: _titleController,
                onChanged: _onTitleChanged,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
                decoration: InputDecoration(
                  hintText: 'Title',
                  hintStyle: theme.textTheme.headlineSmall?.copyWith(
                    color: hintColor,
                    fontWeight: FontWeight.bold,
                  ),
                  border: InputBorder.none,
                  filled: false,
                ),
                maxLines: 2,
                minLines: 1,
              ),
              const SizedBox(height: 16),
              // Content input
              RichTextEditor(
                controller: _contentController,
                onChanged: _onContentChanged,
                textColor: textColor,
              ),
              const SizedBox(height: 24),
              // Tag selector
              TagSelector(
                selectedTags: _selectedTags,
                onTagsChanged: _onTagsChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

