import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/entry_version.dart';
import '../providers/version_provider.dart';

/// Screen for viewing and managing version history of a diary entry
class VersionHistoryScreen extends ConsumerStatefulWidget {
  final String entryId;
  final String currentTitle;

  const VersionHistoryScreen({
    super.key,
    required this.entryId,
    required this.currentTitle,
  });

  @override
  ConsumerState<VersionHistoryScreen> createState() => _VersionHistoryScreenState();
}

class _VersionHistoryScreenState extends ConsumerState<VersionHistoryScreen> {
  EntryVersion? _selectedVersion;
  EntryVersion? _compareVersion;
  bool _isCompareMode = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final versionsAsync = ref.watch(versionHistoryProvider(widget.entryId));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Version History'),
            Text(
              widget.currentTitle,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
        actions: [
          if (_isCompareMode)
            TextButton(
              onPressed: () {
                setState(() {
                  _isCompareMode = false;
                  _compareVersion = null;
                });
              },
              child: const Text('Cancel'),
            ),
        ],
      ),
      body: versionsAsync.when(
        data: (versions) {
          if (versions.isEmpty) {
            return _buildEmptyState(context);
          }
          return _buildVersionList(context, versions);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error loading versions: $error'),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 80,
              color: Colors.grey.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No Version History',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.grey,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Versions are created each time you save changes to this entry.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.withOpacity(0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVersionList(BuildContext context, List<EntryVersion> versions) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Header with version count
        Container(
          padding: const EdgeInsets.all(16),
          color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
          child: Row(
            children: [
              Icon(
                Icons.history,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                '${versions.length} version${versions.length == 1 ? '' : 's'}',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              if (!_isCompareMode)
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _isCompareMode = true;
                    });
                  },
                  icon: const Icon(Icons.compare_arrows, size: 18),
                  label: const Text('Compare'),
                ),
            ],
          ),
        ),
        // Version list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: versions.length,
            itemBuilder: (context, index) {
              final version = versions[index];
              final isLatest = index == 0;
              final isSelected = _selectedVersion?.id == version.id;
              final isCompare = _compareVersion?.id == version.id;

              return _buildVersionTile(
                context,
                version,
                isLatest: isLatest,
                isSelected: isSelected,
                isCompare: isCompare,
              );
            },
          ),
        ),
        // Compare action bar
        if (_isCompareMode && _selectedVersion != null && _compareVersion != null)
          _buildCompareActionBar(context),
      ],
    );
  }

  Widget _buildVersionTile(
    BuildContext context,
    EntryVersion version, {
    required bool isLatest,
    required bool isSelected,
    required bool isCompare,
  }) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('MMM d, yyyy');
    final timeFormat = DateFormat('h:mm a');

    return InkWell(
      onTap: () {
        if (_isCompareMode) {
          _handleCompareSelection(version);
        } else {
          _showVersionPreview(context, version);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected || isCompare
              ? theme.colorScheme.primaryContainer.withOpacity(0.3)
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : isCompare
                    ? theme.colorScheme.secondary
                    : theme.colorScheme.outline.withOpacity(0.2),
            width: isSelected || isCompare ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Version indicator
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isLatest
                    ? theme.colorScheme.primary
                    : theme.colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  'v${version.versionNumber}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isLatest
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Version info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        dateFormat.format(version.savedAt),
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        timeFormat.format(version.savedAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                      if (isLatest) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Latest',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${version.wordCount} words • ${version.characterCount} characters',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                  if (version.changeDescription != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      version.changeDescription!,
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            // Selection indicator for compare mode
            if (_isCompareMode)
              Checkbox(
                value: isSelected || isCompare,
                onChanged: (_) => _handleCompareSelection(version),
              )
            else
              Icon(
                Icons.chevron_right,
                color: theme.colorScheme.onSurface.withOpacity(0.3),
              ),
          ],
        ),
      ),
    );
  }

  void _handleCompareSelection(EntryVersion version) {
    setState(() {
      if (_selectedVersion == null) {
        _selectedVersion = version;
      } else if (_selectedVersion?.id == version.id) {
        _selectedVersion = null;
      } else if (_compareVersion == null) {
        _compareVersion = version;
      } else if (_compareVersion?.id == version.id) {
        _compareVersion = null;
      } else {
        // Replace the older selection
        _compareVersion = version;
      }
    });
  }

  Widget _buildCompareActionBar(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Text(
                'v${_selectedVersion!.versionNumber} vs v${_compareVersion!.versionNumber}',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showCompareView(context),
              icon: const Icon(Icons.compare_arrows, size: 18),
              label: const Text('Compare'),
            ),
          ],
        ),
      ),
    );
  }

  void _showVersionPreview(BuildContext context, EntryVersion version) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Version ${version.versionNumber}',
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        DateFormat('MMMM d, yyyy • h:mm a').format(version.savedAt),
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => _restoreVersion(context, version),
                    icon: const Icon(Icons.restore),
                    label: const Text('Restore'),
                  ),
                ],
              ),
            ),
            const Divider(),
            // Content
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (version.title.isNotEmpty) ...[
                      Text(
                        version.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      version.plainContent,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCompareView(BuildContext context) {
    final theme = Theme.of(context);
    final older = _selectedVersion!.versionNumber < _compareVersion!.versionNumber
        ? _selectedVersion!
        : _compareVersion!;
    final newer = _selectedVersion!.versionNumber > _compareVersion!.versionNumber
        ? _selectedVersion!
        : _compareVersion!;

    final diff = VersionDiff.calculate(older, newer);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Comparing Versions',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildVersionChip(context, older, 'Older'),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(Icons.arrow_forward, size: 16),
                      ),
                      _buildVersionChip(context, newer, 'Newer'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    diff.summary,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            // Side by side comparison
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: _buildVersionColumn(
                      context,
                      older,
                      'v${older.versionNumber}',
                      scrollController,
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: _buildVersionColumn(
                      context,
                      newer,
                      'v${newer.versionNumber}',
                      scrollController,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVersionChip(BuildContext context, EntryVersion version, String label) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        'v${version.versionNumber} ($label)',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: theme.colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }

  Widget _buildVersionColumn(
    BuildContext context,
    EntryVersion version,
    String label,
    ScrollController scrollController,
  ) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Text(
              version.plainContent,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _restoreVersion(BuildContext context, EntryVersion version) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore Version?'),
        content: Text(
          'This will restore your entry to version ${version.versionNumber}. '
          'A new version will be created with the current content before restoring.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Restore'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref.read(versionHistoryProvider(widget.entryId).notifier).restoreVersion(version);
      if (mounted) {
        Navigator.pop(context); // Close bottom sheet
        Navigator.pop(context, true); // Return to editor with refresh signal
      }
    }
  }
}
