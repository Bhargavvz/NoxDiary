import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/diary_entry.dart';
import '../../../domain/entities/mood.dart';
import '../../../domain/entities/tag.dart';
import '../../diary/providers/diary_provider.dart';
import '../widgets/search_filters.dart';
import '../widgets/search_result_card.dart';

// Search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Search filters provider
final searchFiltersProvider = StateProvider<SearchFilters>((ref) {
  return const SearchFilters();
});

class SearchFilters {
  final DateTimeRange? dateRange;
  final int? moodLevel;
  final String? tagId;

  const SearchFilters({
    this.dateRange,
    this.moodLevel,
    this.tagId,
  });

  SearchFilters copyWith({
    DateTimeRange? dateRange,
    int? moodLevel,
    String? tagId,
    bool clearDateRange = false,
    bool clearMood = false,
    bool clearTag = false,
  }) {
    return SearchFilters(
      dateRange: clearDateRange ? null : (dateRange ?? this.dateRange),
      moodLevel: clearMood ? null : (moodLevel ?? this.moodLevel),
      tagId: clearTag ? null : (tagId ?? this.tagId),
    );
  }

  bool get hasFilters => dateRange != null || moodLevel != null || tagId != null;
}

// Filtered search results provider
final filteredSearchProvider = Provider<List<DiaryEntry>>((ref) {
  final query = ref.watch(searchQueryProvider);
  final filters = ref.watch(searchFiltersProvider);
  final entriesAsync = ref.watch(diaryNotifierProvider);

  return entriesAsync.when(
    data: (entries) {
      var results = entries.toList();

      // Apply text search
      if (query.isNotEmpty) {
        final lowerQuery = query.toLowerCase();
        results = results.where((entry) {
          return entry.title.toLowerCase().contains(lowerQuery) ||
              entry.plainContent.toLowerCase().contains(lowerQuery);
        }).toList();
      }

      // Apply date range filter
      if (filters.dateRange != null) {
        results = results.where((entry) {
          return entry.createdAt.isAfter(filters.dateRange!.start
                  .subtract(const Duration(days: 1))) &&
              entry.createdAt.isBefore(
                  filters.dateRange!.end.add(const Duration(days: 1)));
        }).toList();
      }

      // Apply mood filter
      if (filters.moodLevel != null) {
        results = results.where((entry) {
          return entry.mood?.level == filters.moodLevel;
        }).toList();
      }

      // Apply tag filter
      if (filters.tagId != null) {
        results = results.where((entry) {
          return entry.tags.any((tag) => tag.id == filters.tagId);
        }).toList();
      }

      return results;
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();
  bool _showFilters = false;

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    ref.read(searchQueryProvider.notifier).state = value;
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(searchQueryProvider.notifier).state = '';
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final query = ref.watch(searchQueryProvider);
    final filters = ref.watch(searchFiltersProvider);
    final results = ref.watch(filteredSearchProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: filters.hasFilters,
              smallSize: 8,
              child: Icon(
                _showFilters ? Icons.filter_list : Icons.filter_list_outlined,
              ),
            ),
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
            tooltip: 'Filters',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              focusNode: _focusNode,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search entries...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      )
                    : null,
              ),
            ),
          ),
          // Filters
          if (_showFilters)
            SearchFiltersWidget(
              filters: filters,
              onFiltersChanged: (newFilters) {
                ref.read(searchFiltersProvider.notifier).state = newFilters;
              },
            ),
          // Active filters chips
          if (filters.hasFilters)
            _buildActiveFiltersChips(context, filters),
          // Results
          Expanded(
            child: _buildResults(context, results, query),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveFiltersChips(BuildContext context, SearchFilters filters) {
    final theme = Theme.of(context);
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (filters.dateRange != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Chip(
                label: Text(
                  '${_formatDate(filters.dateRange!.start)} - ${_formatDate(filters.dateRange!.end)}',
                  style: const TextStyle(fontSize: 12),
                ),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () {
                  ref.read(searchFiltersProvider.notifier).state =
                      filters.copyWith(clearDateRange: true);
                },
              ),
            ),
          if (filters.moodLevel != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Chip(
                avatar: Text(Mood.fromLevel(filters.moodLevel!).emoji),
                label: Text(
                  Mood.fromLevel(filters.moodLevel!).label,
                  style: const TextStyle(fontSize: 12),
                ),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () {
                  ref.read(searchFiltersProvider.notifier).state =
                      filters.copyWith(clearMood: true);
                },
              ),
            ),
          if (filters.tagId != null)
            Chip(
              label: const Text(
                'Tagged',
                style: TextStyle(fontSize: 12),
              ),
              deleteIcon: const Icon(Icons.close, size: 16),
              onDeleted: () {
                ref.read(searchFiltersProvider.notifier).state =
                    filters.copyWith(clearTag: true);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildResults(
    BuildContext context,
    List<DiaryEntry> results,
    String query,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (query.isEmpty && !ref.read(searchFiltersProvider).hasFilters) {
      return _buildInitialState(context);
    }

    if (results.isEmpty) {
      return _buildEmptyState(context);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: results.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              '${results.length} ${results.length == 1 ? 'result' : 'results'}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
          );
        }
        
        final entry = results[index - 1];
        return SearchResultCard(
          entry: entry,
          searchQuery: query,
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRouter.diaryDetail,
              arguments: entry.id,
            );
          },
        );
      },
    );
  }

  Widget _buildInitialState(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 64,
            color: isDark
                ? AppColors.textTertiaryDark
                : AppColors.textTertiaryLight,
          ),
          const SizedBox(height: 16),
          Text(
            'Search your diary',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Find entries by title, content, or use filters',
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: isDark
                ? AppColors.textTertiaryDark
                : AppColors.textTertiaryLight,
          ),
          const SizedBox(height: 16),
          Text(
            'No results found',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try different keywords or filters',
            style: theme.textTheme.bodySmall?.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
