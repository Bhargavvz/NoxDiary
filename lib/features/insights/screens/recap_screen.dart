import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/mood.dart';
import '../../diary/providers/diary_provider.dart';
import '../../diary/providers/streak_provider.dart';
import '../../ai/providers/ai_provider.dart';

enum RecapPeriod { weekly, monthly, yearly }

class RecapScreen extends ConsumerStatefulWidget {
  final RecapPeriod initialPeriod;

  const RecapScreen({
    super.key,
    this.initialPeriod = RecapPeriod.monthly,
  });

  @override
  ConsumerState<RecapScreen> createState() => _RecapScreenState();
}

class _RecapScreenState extends ConsumerState<RecapScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late RecapPeriod _selectedPeriod;

  @override
  void initState() {
    super.initState();
    _selectedPeriod = widget.initialPeriod;
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: _selectedPeriod.index,
    );
    _tabController.addListener(() {
      setState(() {
        _selectedPeriod = RecapPeriod.values[_tabController.index];
      });
    });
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
    final entriesAsync = ref.watch(allEntriesProvider);
    final streakState = ref.watch(streakProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                _getPeriodTitle(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary,
                      AppColors.secondary,
                    ],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Text(
                        _getRecapEmoji(),
                        style: const TextStyle(fontSize: 48),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your ${_selectedPeriod.name.capitalize()} Journey',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                color: isDark ? AppColors.backgroundDark : Colors.white,
                child: TabBar(
                  controller: _tabController,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: isDark 
                      ? AppColors.textSecondaryDark 
                      : AppColors.textSecondaryLight,
                  indicatorColor: AppColors.primary,
                  tabs: const [
                    Tab(text: 'Weekly'),
                    Tab(text: 'Monthly'),
                    Tab(text: 'Yearly'),
                  ],
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: entriesAsync.when(
              data: (entries) => Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats Overview
                    _buildStatsOverview(context, entries, streakState),
                    const SizedBox(height: 24),

                    // Mood Journey
                    _buildMoodJourney(context, entries),
                    const SizedBox(height: 24),

                    // Writing Activity
                    _buildWritingActivity(context, entries),
                    const SizedBox(height: 24),

                    // Highlights
                    _buildHighlights(context, entries),
                    const SizedBox(height: 24),

                    // AI Insights (if enabled)
                    _buildAIInsights(context),
                    const SizedBox(height: 24),

                    // Achievements
                    _buildAchievementsSummary(context),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, s) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text('Error: $e'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsOverview(
    BuildContext context,
    List<dynamic> entries,
    StreakState streakState,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final periodEntries = _filterEntriesByPeriod(entries);

    int totalWords = 0;
    for (final entry in periodEntries) {
      totalWords += (entry.plainContent as String).split(RegExp(r'\s+')).length;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Overview',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  context,
                  icon: Icons.book_outlined,
                  label: 'Entries',
                  value: '${periodEntries.length}',
                  color: AppColors.primary,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  context,
                  icon: Icons.text_fields,
                  label: 'Words',
                  value: _formatNumber(totalWords),
                  color: AppColors.secondary,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  context,
                  icon: Icons.local_fire_department,
                  label: 'Best Streak',
                  value: '${streakState.longestStreak}',
                  color: AppColors.moodAwesome,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          ),
        ),
      ],
    );
  }

  Widget _buildMoodJourney(BuildContext context, List<dynamic> entries) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final periodEntries = _filterEntriesByPeriod(entries);

    // Calculate mood distribution
    final moodCounts = <int, int>{};
    for (final entry in periodEntries) {
      if (entry.mood != null) {
        final level = entry.mood!.level;
        moodCounts[level] = (moodCounts[level] ?? 0) + 1;
      }
    }

    // Calculate average mood
    double avgMood = 0;
    if (moodCounts.isNotEmpty) {
      int total = 0;
      int count = 0;
      moodCounts.forEach((level, c) {
        total += level * c;
        count += c;
      });
      avgMood = total / count;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Mood Journey',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Mood.fromLevel(avgMood.round()).color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      Mood.fromLevel(avgMood.round()).emoji,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Avg: ${avgMood.toStringAsFixed(1)}',
                      style: TextStyle(
                        color: Mood.fromLevel(avgMood.round()).color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Mood distribution bars
          if (moodCounts.isNotEmpty)
            ...List.generate(5, (index) {
              final level = 5 - index;
              final count = moodCounts[level] ?? 0;
              final maxCount = moodCounts.values.reduce((a, b) => a > b ? a : b);
              final percentage = maxCount > 0 ? count / maxCount : 0.0;
              final mood = Mood.fromLevel(level);

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Text(mood.emoji, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Stack(
                        children: [
                          Container(
                            height: 24,
                            decoration: BoxDecoration(
                              color: isDark 
                                  ? Colors.white.withOpacity(0.1)
                                  : Colors.black.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: percentage,
                            child: Container(
                              height: 24,
                              decoration: BoxDecoration(
                                color: mood.color,
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 30,
                      child: Text(
                        '$count',
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            })
          else
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No mood data for this period',
                  style: TextStyle(
                    color: isDark 
                        ? AppColors.textSecondaryDark 
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWritingActivity(BuildContext context, List<dynamic> entries) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final periodEntries = _filterEntriesByPeriod(entries);

    // Group by day of week
    final dayActivity = <int, int>{};
    for (var i = 1; i <= 7; i++) {
      dayActivity[i] = 0;
    }
    for (final entry in periodEntries) {
      final day = entry.createdAt.weekday;
      dayActivity[day] = (dayActivity[day] ?? 0) + 1;
    }

    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final maxActivity = dayActivity.values.reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Writing Activity',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: (maxActivity + 1).toDouble(),
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            days[value.toInt()],
                            style: TextStyle(
                              color: isDark 
                                  ? AppColors.textSecondaryDark 
                                  : AppColors.textSecondaryLight,
                              fontSize: 11,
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
                  final activity = dayActivity[index + 1] ?? 0;
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: activity.toDouble(),
                        color: AppColors.primary,
                        width: 20,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlights(BuildContext context, List<dynamic> entries) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final periodEntries = _filterEntriesByPeriod(entries);

    // Find longest entry
    dynamic longestEntry;
    int maxWords = 0;
    for (final entry in periodEntries) {
      final words = (entry.plainContent as String).split(RegExp(r'\s+')).length;
      if (words > maxWords) {
        maxWords = words;
        longestEntry = entry;
      }
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Highlights',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          if (longestEntry != null) ...[
            _buildHighlightItem(
              context,
              icon: Icons.star,
              title: 'Longest Entry',
              subtitle: '${longestEntry.title} • $maxWords words',
              color: AppColors.moodAwesome,
            ),
            const SizedBox(height: 12),
          ],

          _buildHighlightItem(
            context,
            icon: Icons.edit_calendar,
            title: 'Total Days Written',
            subtitle: '${_getUniqueDays(periodEntries)} days',
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark 
                      ? AppColors.textSecondaryDark 
                      : AppColors.textSecondaryLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAIInsights(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final aiState = ref.watch(aiProvider);

    if (!aiState.isEnabled) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.1),
            AppColors.secondary.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'AI Insights',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Based on your ${_selectedPeriod.name} journaling, you seem to be maintaining a healthy reflection practice. Your most productive writing days are in the evening.',
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.5,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              // Generate detailed insights
            },
            child: const Text('Generate Detailed Insights'),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsSummary(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Achievements Unlocked',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildAchievementBadge('📝', 'First Entry'),
              _buildAchievementBadge('🔥', '7-Day Streak'),
              _buildAchievementBadge('📖', '10 Entries'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementBadge(String emoji, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods
  String _getPeriodTitle() {
    switch (_selectedPeriod) {
      case RecapPeriod.weekly:
        return 'This Week';
      case RecapPeriod.monthly:
        return DateFormat('MMMM yyyy').format(DateTime.now());
      case RecapPeriod.yearly:
        return '${DateTime.now().year}';
    }
  }

  String _getRecapEmoji() {
    switch (_selectedPeriod) {
      case RecapPeriod.weekly:
        return '📅';
      case RecapPeriod.monthly:
        return '📆';
      case RecapPeriod.yearly:
        return '🎊';
    }
  }

  List<dynamic> _filterEntriesByPeriod(List<dynamic> entries) {
    final now = DateTime.now();
    return entries.where((entry) {
      final date = entry.createdAt as DateTime;
      switch (_selectedPeriod) {
        case RecapPeriod.weekly:
          final weekAgo = now.subtract(const Duration(days: 7));
          return date.isAfter(weekAgo);
        case RecapPeriod.monthly:
          return date.year == now.year && date.month == now.month;
        case RecapPeriod.yearly:
          return date.year == now.year;
      }
    }).toList();
  }

  int _getUniqueDays(List<dynamic> entries) {
    final days = <String>{};
    for (final entry in entries) {
      days.add(DateFormat('yyyy-MM-dd').format(entry.createdAt as DateTime));
    }
    return days.length;
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
