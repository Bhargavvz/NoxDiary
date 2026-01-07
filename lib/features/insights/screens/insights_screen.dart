import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/mood.dart';
import '../../diary/providers/diary_provider.dart';
import '../widgets/mood_chart.dart';
import '../widgets/mood_distribution_chart.dart';
import '../widgets/insights_stats_card.dart';
import '../widgets/writing_streak_card.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPeriod = 'Week';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final entriesAsync = ref.watch(diaryNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Mood'),
            Tab(text: 'Activity'),
          ],
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: isDark
              ? AppColors.textSecondaryDark
              : AppColors.textSecondaryLight,
        ),
      ),
      body: entriesAsync.when(
        data: (entries) {
          if (entries.isEmpty) {
            return _buildEmptyState(context);
          }
          return TabBarView(
            controller: _tabController,
            children: [
              _buildOverviewTab(context, entries),
              _buildMoodTab(context, entries),
              _buildActivityTab(context, entries),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Error loading insights')),
      ),
    );
  }

  Widget _buildOverviewTab(BuildContext context, List<dynamic> entries) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Calculate stats
    final totalEntries = entries.length;
    final favoriteEntries = entries.where((e) => e.isFavorite).length;
    final entriesWithMood = entries.where((e) => e.mood != null);
    final avgMood = entriesWithMood.isNotEmpty
        ? entriesWithMood.map((e) => e.mood!.level).reduce((a, b) => a + b) /
            entriesWithMood.length
        : 0.0;

    // Calculate streak
    final streak = _calculateStreak(entries);

    // Words count estimate
    final totalWords = entries.fold<int>(0, (sum, entry) {
      return sum + (entry.plainContent as String).split(' ').length;
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Writing Streak Card
          WritingStreakCard(
            currentStreak: streak,
            longestStreak: streak, // TODO: Track longest streak separately
          ),
          const SizedBox(height: 16),
          // Stats Grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
            children: [
              InsightsStatsCard(
                icon: Icons.book_outlined,
                iconColor: AppColors.primary,
                label: 'Total Entries',
                value: totalEntries.toString(),
              ),
              InsightsStatsCard(
                icon: Icons.favorite_outline,
                iconColor: AppColors.error,
                label: 'Favorites',
                value: favoriteEntries.toString(),
              ),
              InsightsStatsCard(
                icon: Icons.emoji_emotions_outlined,
                iconColor: AppColors.moodGood,
                label: 'Avg Mood',
                value: avgMood > 0 ? avgMood.toStringAsFixed(1) : '-',
                suffix: Mood.fromLevel(avgMood.round()).emoji,
              ),
              InsightsStatsCard(
                icon: Icons.text_fields,
                iconColor: AppColors.secondary,
                label: 'Words Written',
                value: _formatNumber(totalWords),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Mood Trend
          Text(
            'Mood Trend',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: MoodChart(
              entries: entries.cast(),
              period: _selectedPeriod,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodTab(BuildContext context, List<dynamic> entries) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Mood distribution
    final moodCounts = <int, int>{};
    for (var entry in entries) {
      if (entry.mood != null) {
        moodCounts[entry.mood!.level] =
            (moodCounts[entry.mood!.level] ?? 0) + 1;
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Period Selector
          _buildPeriodSelector(context),
          const SizedBox(height: 24),
          // Mood Distribution Chart
          Text(
            'Mood Distribution',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: MoodDistributionChart(moodCounts: moodCounts),
          ),
          const SizedBox(height: 24),
          // Mood breakdown list
          Text(
            'Mood Breakdown',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...Mood.allMoods.map((mood) {
            final count = moodCounts[mood.level] ?? 0;
            final percentage =
                entries.isNotEmpty ? (count / entries.length * 100) : 0.0;
            return _buildMoodBreakdownItem(
              context,
              mood,
              count,
              percentage,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActivityTab(BuildContext context, List<dynamic> entries) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Entries by day of week
    final dayOfWeekCounts = <int, int>{};
    for (var entry in entries) {
      final dow = entry.createdAt.weekday;
      dayOfWeekCounts[dow] = (dayOfWeekCounts[dow] ?? 0) + 1;
    }

    // Entries by hour
    final hourCounts = <int, int>{};
    for (var entry in entries) {
      final hour = entry.createdAt.hour;
      hourCounts[hour] = (hourCounts[hour] ?? 0) + 1;
    }

    // Find most active day and hour
    final mostActiveDay = dayOfWeekCounts.entries.isEmpty
        ? null
        : dayOfWeekCounts.entries.reduce((a, b) => a.value > b.value ? a : b);
    final mostActiveHour = hourCounts.entries.isEmpty
        ? null
        : hourCounts.entries.reduce((a, b) => a.value > b.value ? a : b);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Activity Summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildActivityStat(
                      'Most Active Day',
                      mostActiveDay != null
                          ? _getDayName(mostActiveDay.key)
                          : '-',
                      Icons.calendar_today,
                    ),
                    Container(
                      width: 1,
                      height: 50,
                      color: Colors.white24,
                    ),
                    _buildActivityStat(
                      'Preferred Time',
                      mostActiveHour != null
                          ? _formatHour(mostActiveHour.key)
                          : '-',
                      Icons.access_time,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Weekly Activity Chart
          Text(
            'Weekly Activity',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: _buildWeeklyChart(context, dayOfWeekCounts),
          ),
          const SizedBox(height: 24),
          // Daily Activity Chart
          Text(
            'Time of Day',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: _buildHourlyChart(context, hourCounts),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector(BuildContext context) {
    final periods = ['Week', 'Month', 'Year'];

    return Row(
      children: periods.map((period) {
        final isSelected = _selectedPeriod == period;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(period),
            selected: isSelected,
            onSelected: (selected) {
              if (selected) {
                setState(() {
                  _selectedPeriod = period;
                });
              }
            },
            selectedColor: AppColors.primary.withOpacity(0.2),
            labelStyle: TextStyle(
              color: isSelected ? AppColors.primary : null,
              fontWeight: isSelected ? FontWeight.bold : null,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMoodBreakdownItem(
    BuildContext context,
    Mood mood,
    int count,
    double percentage,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = _getMoodColor(mood.level);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(mood.emoji, style: const TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      mood.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '$count entries',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: percentage / 100,
                  backgroundColor: color.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyChart(BuildContext context, Map<int, int> dayOfWeekCounts) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (dayOfWeekCounts.values.isEmpty
                ? 10
                : dayOfWeekCounts.values.reduce((a, b) => a > b ? a : b))
            .toDouble() *
            1.2,
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    days[value.toInt()],
                    style: TextStyle(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                      fontSize: 12,
                    ),
                  ),
                );
              },
            ),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(7, (index) {
          final count = dayOfWeekCounts[index + 1] ?? 0;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: count.toDouble(),
                color: AppColors.primary,
                width: 24,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildHourlyChart(BuildContext context, Map<int, int> hourCounts) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Group hours into 6 periods
    final periods = <int, int>{};
    for (var i = 0; i < 24; i++) {
      final periodIndex = i ~/ 4;
      periods[periodIndex] = (periods[periodIndex] ?? 0) + (hourCounts[i] ?? 0);
    }

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (periods.values.isEmpty
                ? 10
                : periods.values.reduce((a, b) => a > b ? a : b))
            .toDouble() *
            1.2,
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                const labels = ['0-4', '4-8', '8-12', '12-16', '16-20', '20-24'];
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    labels[value.toInt()],
                    style: TextStyle(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                      fontSize: 10,
                    ),
                  ),
                );
              },
            ),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(6, (index) {
          final count = periods[index] ?? 0;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: count.toDouble(),
                color: AppColors.secondary,
                width: 32,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
            ],
          );
        }),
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
            Icons.insights_outlined,
            size: 64,
            color: isDark
                ? AppColors.textTertiaryDark
                : AppColors.textTertiaryLight,
          ),
          const SizedBox(height: 16),
          Text(
            'No insights yet',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start writing to see your patterns',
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

  int _calculateStreak(List<dynamic> entries) {
    if (entries.isEmpty) return 0;

    final dates = entries.map((e) => DateTime(
          e.createdAt.year,
          e.createdAt.month,
          e.createdAt.day,
        )).toSet().toList()
      ..sort((a, b) => b.compareTo(a));

    if (dates.isEmpty) return 0;

    var today = DateTime.now();
    today = DateTime(today.year, today.month, today.day);

    // Check if wrote today or yesterday
    if (dates.first.difference(today).inDays.abs() > 1) {
      return 0;
    }

    var streak = 1;
    var currentDate = dates.first;

    for (var i = 1; i < dates.length; i++) {
      final diff = currentDate.difference(dates[i]).inDays;
      if (diff == 1) {
        streak++;
        currentDate = dates[i];
      } else {
        break;
      }
    }

    return streak;
  }

  Color _getMoodColor(int level) {
    switch (level) {
      case 5:
        return AppColors.moodExcellent;
      case 4:
        return AppColors.moodGood;
      case 3:
        return AppColors.moodNeutral;
      case 2:
        return AppColors.moodBad;
      case 1:
        return AppColors.moodTerrible;
      default:
        return AppColors.moodNeutral;
    }
  }

  String _getDayName(int day) {
    const days = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[day];
  }

  String _formatHour(int hour) {
    if (hour == 0) return '12 AM';
    if (hour < 12) return '$hour AM';
    if (hour == 12) return '12 PM';
    return '${hour - 12} PM';
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    }
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}
