import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../diary/providers/diary_provider.dart';

enum ExportFormat { pdf, txt, markdown, json }

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  ExportFormat _selectedFormat = ExportFormat.pdf;
  DateTimeRange? _dateRange;
  bool _includeMedia = true;
  bool _includeMood = true;
  bool _includeTags = true;
  bool _isExporting = false;
  List<String> _selectedEntryIds = [];
  bool _selectAll = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final entriesAsync = ref.watch(diaryNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Export'),
        centerTitle: true,
      ),
      body: entriesAsync.when(
        data: (entries) {
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              // Export Summary Card
              _buildExportSummary(context, entries.length),
              const SizedBox(height: 24),

              // Format Selection
              _buildSectionHeader(context, 'Export Format'),
              const SizedBox(height: 8),
              _buildFormatSelector(context),
              const SizedBox(height: 24),

              // Date Range Selection
              _buildSectionHeader(context, 'Date Range'),
              _buildDateRangeSelector(context, entries),
              const SizedBox(height: 24),

              // Include Options
              _buildSectionHeader(context, 'Include'),
              _buildIncludeOptions(context),
              const SizedBox(height: 24),

              // Entry Selection
              _buildSectionHeader(context, 'Entries'),
              _buildEntrySelection(context, entries),
              const SizedBox(height: 32),

              // Export Button
              _buildExportButton(context, entries),
              const SizedBox(height: 16),

              // Import Section
              _buildImportSection(context),
              const SizedBox(height: 32),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Error loading entries')),
      ),
    );
  }

  Widget _buildExportSummary(BuildContext context, int totalEntries) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selectedCount = _selectAll ? totalEntries : _selectedEntryIds.length;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.file_download_outlined,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Export Your Diary',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$selectedCount entries selected',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _getFormatExtension(_selectedFormat).toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildFormatSelector(BuildContext context) {
    final formats = [
      _FormatOption(
        format: ExportFormat.pdf,
        icon: Icons.picture_as_pdf,
        name: 'PDF',
        description: 'Beautiful formatted document',
        color: const Color(0xFFE53935),
      ),
      _FormatOption(
        format: ExportFormat.txt,
        icon: Icons.description,
        name: 'TXT',
        description: 'Plain text file',
        color: const Color(0xFF757575),
      ),
      _FormatOption(
        format: ExportFormat.markdown,
        icon: Icons.code,
        name: 'Markdown',
        description: 'For developers & writers',
        color: const Color(0xFF424242),
      ),
      _FormatOption(
        format: ExportFormat.json,
        icon: Icons.data_object,
        name: 'JSON',
        description: 'For backup & import',
        color: const Color(0xFFFFA726),
      ),
    ];

    return Container(
      height: 100,
      margin: const EdgeInsets.only(left: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: formats.length,
        itemBuilder: (context, index) {
          final option = formats[index];
          final isSelected = _selectedFormat == option.format;
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedFormat = option.format;
              });
            },
            child: Container(
              width: 120,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? option.color.withOpacity(0.1)
                    : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? option.color
                      : (isDark ? AppColors.dividerDark : AppColors.dividerLight),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    option.icon,
                    color: isSelected ? option.color : null,
                    size: 28,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    option.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isSelected ? option.color : null,
                    ),
                  ),
                  Text(
                    option.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 9,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDateRangeSelector(BuildContext context, List<dynamic> entries) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final presets = [
      _DatePreset('All Time', null),
      _DatePreset('This Month', DateTimeRange(
        start: DateTime(DateTime.now().year, DateTime.now().month, 1),
        end: DateTime.now(),
      )),
      _DatePreset('Last 30 Days', DateTimeRange(
        start: DateTime.now().subtract(const Duration(days: 30)),
        end: DateTime.now(),
      )),
      _DatePreset('This Year', DateTimeRange(
        start: DateTime(DateTime.now().year, 1, 1),
        end: DateTime.now(),
      )),
      _DatePreset('Custom', null),
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Preset Buttons
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: presets.map((preset) {
              final isSelected = preset.label == 'All Time' && _dateRange == null ||
                  (preset.range != null && _dateRange == preset.range);
              final isCustom = preset.label == 'Custom';

              return GestureDetector(
                onTap: () {
                  if (isCustom) {
                    _selectCustomDateRange(context);
                  } else {
                    setState(() {
                      _dateRange = preset.range;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withOpacity(0.1)
                        : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : (isDark ? AppColors.dividerDark : AppColors.dividerLight),
                    ),
                  ),
                  child: Text(
                    preset.label,
                    style: TextStyle(
                      color: isSelected ? AppColors.primary : null,
                      fontWeight: isSelected ? FontWeight.bold : null,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (_dateRange != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.date_range, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    '${DateFormat('MMM d, y').format(_dateRange!.start)} - '
                    '${DateFormat('MMM d, y').format(_dateRange!.end)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildIncludeOptions(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: Column(
        children: [
          _buildIncludeOption(
            context,
            icon: Icons.image_outlined,
            title: 'Media Attachments',
            subtitle: 'Photos, videos, voice recordings',
            value: _includeMedia,
            onChanged: (v) => setState(() => _includeMedia = v),
            enabled: _selectedFormat == ExportFormat.pdf,
          ),
          const Divider(height: 1),
          _buildIncludeOption(
            context,
            icon: Icons.emoji_emotions_outlined,
            title: 'Mood Information',
            subtitle: 'Mood emoji and level',
            value: _includeMood,
            onChanged: (v) => setState(() => _includeMood = v),
          ),
          const Divider(height: 1),
          _buildIncludeOption(
            context,
            icon: Icons.label_outlined,
            title: 'Tags',
            subtitle: 'Category tags for entries',
            value: _includeTags,
            onChanged: (v) => setState(() => _includeTags = v),
          ),
        ],
      ),
    );
  }

  Widget _buildIncludeOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool enabled = true,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListTile(
      leading: Icon(
        icon,
        color: enabled ? AppColors.primary : AppColors.textTertiaryLight,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: enabled ? null : AppColors.textTertiaryLight,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
        ),
      ),
      trailing: Switch.adaptive(
        value: value && enabled,
        onChanged: enabled ? onChanged : null,
        activeColor: AppColors.primary,
      ),
    );
  }

  Widget _buildEntrySelection(BuildContext context, List<dynamic> entries) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Filter entries by date range
    final filteredEntries = _dateRange != null
        ? entries.where((e) =>
            e.createdAt.isAfter(_dateRange!.start.subtract(const Duration(days: 1))) &&
            e.createdAt.isBefore(_dateRange!.end.add(const Duration(days: 1))))
            .toList()
        : entries;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Checkbox(
              value: _selectAll,
              onChanged: (v) {
                setState(() {
                  _selectAll = v ?? true;
                  if (_selectAll) {
                    _selectedEntryIds.clear();
                  }
                });
              },
              activeColor: AppColors.primary,
            ),
            title: Text(
              'Select All',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              '${filteredEntries.length} entries in selected range',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
            trailing: TextButton(
              onPressed: () => _showEntryPicker(context, filteredEntries),
              child: const Text('Pick Entries'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportButton(BuildContext context, List<dynamic> entries) {
    final filteredEntries = _dateRange != null
        ? entries.where((e) =>
            e.createdAt.isAfter(_dateRange!.start.subtract(const Duration(days: 1))) &&
            e.createdAt.isBefore(_dateRange!.end.add(const Duration(days: 1))))
            .toList()
        : entries;

    final selectedCount = _selectAll ? filteredEntries.length : _selectedEntryIds.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ElevatedButton(
        onPressed: selectedCount > 0 && !_isExporting ? () => _performExport(context) : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isExporting
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.file_download),
                  const SizedBox(width: 8),
                  Text(
                    'Export $selectedCount Entries as ${_getFormatExtension(_selectedFormat).toUpperCase()}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildImportSection(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.upload_file, color: AppColors.info, size: 20),
              const SizedBox(width: 8),
              Text(
                'Import Entries',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Import diary entries from a JSON or TXT file exported from NOXDIARY or other apps.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _importFromJson(context),
                  icon: const Icon(Icons.data_object),
                  label: const Text('JSON'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _importFromTxt(context),
                  icon: const Icon(Icons.description),
                  label: const Text('TXT'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _selectCustomDateRange(BuildContext context) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _dateRange = picked;
      });
    }
  }

  void _showEntryPicker(BuildContext context, List<dynamic> entries) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;

          return StatefulBuilder(
            builder: (context, setModalState) {
              return Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  children: [
                    // Handle
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    // Title
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Select Entries',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _selectAll = false;
                              });
                              Navigator.pop(context);
                            },
                            child: const Text('Done'),
                          ),
                        ],
                      ),
                    ),
                    // List
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: entries.length,
                        itemBuilder: (context, index) {
                          final entry = entries[index];
                          final isSelected = _selectedEntryIds.contains(entry.id);

                          return CheckboxListTile(
                            value: isSelected,
                            onChanged: (v) {
                              setModalState(() {
                                setState(() {
                                  if (v == true) {
                                    _selectedEntryIds.add(entry.id);
                                  } else {
                                    _selectedEntryIds.remove(entry.id);
                                  }
                                  _selectAll = false;
                                });
                              });
                            },
                            activeColor: AppColors.primary,
                            title: Text(
                              entry.title.isEmpty ? 'Untitled' : entry.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              DateFormat('MMM d, y').format(entry.createdAt),
                            ),
                            secondary: entry.mood != null
                                ? Text(entry.mood!.emoji, style: const TextStyle(fontSize: 24))
                                : null,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _performExport(BuildContext context) async {
    setState(() {
      _isExporting = true;
    });

    // Simulate export
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isExporting = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Text('Exported as ${_getFormatExtension(_selectedFormat).toUpperCase()}'),
            ],
          ),
          backgroundColor: AppColors.success,
          action: SnackBarAction(
            label: 'Share',
            textColor: Colors.white,
            onPressed: () {
              // Share file
            },
          ),
        ),
      );
    }
  }

  void _importFromJson(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Select JSON file to import...')),
    );
  }

  void _importFromTxt(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Select TXT file to import...')),
    );
  }

  String _getFormatExtension(ExportFormat format) {
    switch (format) {
      case ExportFormat.pdf:
        return 'pdf';
      case ExportFormat.txt:
        return 'txt';
      case ExportFormat.markdown:
        return 'md';
      case ExportFormat.json:
        return 'json';
    }
  }
}

class _FormatOption {
  final ExportFormat format;
  final IconData icon;
  final String name;
  final String description;
  final Color color;

  _FormatOption({
    required this.format,
    required this.icon,
    required this.name,
    required this.description,
    required this.color,
  });
}

class _DatePreset {
  final String label;
  final DateTimeRange? range;

  _DatePreset(this.label, this.range);
}
