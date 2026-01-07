import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/mood.dart';
import '../screens/search_screen.dart';

class SearchFiltersWidget extends StatelessWidget {
  final SearchFilters filters;
  final Function(SearchFilters) onFiltersChanged;

  const SearchFiltersWidget({
    super.key,
    required this.filters,
    required this.onFiltersChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date Range
          Text(
            'Date Range',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _selectDateRange(context),
                  icon: const Icon(Icons.date_range, size: 18),
                  label: Text(
                    filters.dateRange != null
                        ? '${_formatDate(filters.dateRange!.start)} - ${_formatDate(filters.dateRange!.end)}'
                        : 'Select dates',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Mood Filter
          Text(
            'Mood',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: Mood.allMoods.map((mood) {
              final isSelected = filters.moodLevel == mood.level;
              return FilterChip(
                label: Text(mood.emoji),
                selected: isSelected,
                onSelected: (selected) {
                  onFiltersChanged(
                    selected
                        ? filters.copyWith(moodLevel: mood.level)
                        : filters.copyWith(clearMood: true),
                  );
                },
                selectedColor: AppColors.primary.withOpacity(0.2),
                checkmarkColor: AppColors.primary,
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Clear All Filters
          if (filters.hasFilters)
            Center(
              child: TextButton.icon(
                onPressed: () {
                  onFiltersChanged(const SearchFilters());
                },
                icon: const Icon(Icons.clear_all, size: 18),
                label: const Text('Clear all filters'),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: filters.dateRange ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 30)),
            end: now,
          ),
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
      onFiltersChanged(filters.copyWith(dateRange: picked));
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}';
  }
}
