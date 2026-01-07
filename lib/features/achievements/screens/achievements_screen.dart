import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/achievement.dart';
import '../../diary/providers/diary_provider.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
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
        title: const Text('Achievements'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Entries'),
            Tab(text: 'Streaks'),
            Tab(text: 'Special'),
          ],
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor:
              isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
        ),
      ),
      body: entriesAsync.when(
        data: (entries) {
          final stats = _calculateStats(entries);
          return Column(
            children: [
              // Progress Header
              _buildProgressHeader(context, stats),
              // Achievement Tabs
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildAllAchievements(context, stats),
                    _buildCategoryAchievements(context, stats, AchievementType.entries),
                    _buildCategoryAchievements(context, stats, AchievementType.streak),
                    _buildSpecialAchievements(context, stats),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Error loading achievements')),
      ),
    );
  }

  _AchievementStats _calculateStats(List<dynamic> entries) {
    final totalEntries = entries.length;
    
    // Calculate streak
    int currentStreak = 0;
    if (entries.isNotEmpty) {
      final dates = entries
          .map((e) => DateTime(
                e.createdAt.year,
                e.createdAt.month,
                e.createdAt.day,
              ))
          .toSet()
          .toList()
        ..sort((a, b) => b.compareTo(a));

      if (dates.isNotEmpty) {
        var today = DateTime.now();
        today = DateTime(today.year, today.month, today.day);

        if (dates.first.difference(today).inDays.abs() <= 1) {
          currentStreak = 1;
          var currentDate = dates.first;

          for (var i = 1; i < dates.length; i++) {
            final diff = currentDate.difference(dates[i]).inDays;
            if (diff == 1) {
              currentStreak++;
              currentDate = dates[i];
            } else {
              break;
            }
          }
        }
      }
    }

    // Calculate total words
    final totalWords = entries.fold<int>(0, (sum, entry) {
      return sum + (entry.plainContent as String).split(' ').length;
    });

    // Check special achievements
    final hasNightOwl = entries.any((e) => e.createdAt.hour >= 0 && e.createdAt.hour < 4);
    final hasEarlyBird = entries.any((e) => e.createdAt.hour >= 4 && e.createdAt.hour < 6);

    return _AchievementStats(
      totalEntries: totalEntries,
      currentStreak: currentStreak,
      longestStreak: currentStreak, // TODO: Track separately
      totalWords: totalWords,
      hasNightOwl: hasNightOwl,
      hasEarlyBird: hasEarlyBird,
    );
  }

  List<Achievement> _getUnlockedAchievements(_AchievementStats stats) {
    return Achievements.all.where((a) => _isAchievementUnlocked(a, stats)).toList();
  }

  bool _isAchievementUnlocked(Achievement achievement, _AchievementStats stats) {
    switch (achievement.type) {
      case AchievementType.entries:
        return stats.totalEntries >= achievement.threshold;
      case AchievementType.streak:
        return stats.currentStreak >= achievement.threshold;
      case AchievementType.words:
        return stats.totalWords >= achievement.threshold;
      case AchievementType.mood:
        return false; // TODO: Implement mood tracking
      case AchievementType.special:
        if (achievement.id == 'night_owl') return stats.hasNightOwl;
        if (achievement.id == 'early_bird') return stats.hasEarlyBird;
        return false;
    }
  }

  double _getAchievementProgress(Achievement achievement, _AchievementStats stats) {
    switch (achievement.type) {
      case AchievementType.entries:
        return (stats.totalEntries / achievement.threshold).clamp(0.0, 1.0);
      case AchievementType.streak:
        return (stats.currentStreak / achievement.threshold).clamp(0.0, 1.0);
      case AchievementType.words:
        return (stats.totalWords / achievement.threshold).clamp(0.0, 1.0);
      case AchievementType.mood:
        return 0.0;
      case AchievementType.special:
        return _isAchievementUnlocked(achievement, stats) ? 1.0 : 0.0;
    }
  }

  Widget _buildProgressHeader(BuildContext context, _AchievementStats stats) {
    final theme = Theme.of(context);
    final unlockedCount = _getUnlockedAchievements(stats).length;
    final totalCount = Achievements.all.length;
    final progress = unlockedCount / totalCount;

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
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$unlockedCount / $totalCount',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Achievements Unlocked',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 60,
                      height: 60,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 6,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('📝', '${stats.totalEntries}', 'Entries'),
              _buildStatItem('🔥', '${stats.currentStreak}', 'Streak'),
              _buildStatItem('✍️', _formatNumber(stats.totalWords), 'Words'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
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

  Widget _buildAllAchievements(BuildContext context, _AchievementStats stats) {
    final unlocked = Achievements.all.where((a) => _isAchievementUnlocked(a, stats)).toList();
    final locked = Achievements.all.where((a) => !_isAchievementUnlocked(a, stats)).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (unlocked.isNotEmpty) ...[
          _buildSectionTitle(context, '🏆 Unlocked', unlocked.length),
          const SizedBox(height: 12),
          ...unlocked.map((a) => _buildAchievementCard(context, a, stats, true)),
        ],
        if (locked.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildSectionTitle(context, '🔒 Locked', locked.length),
          const SizedBox(height: 12),
          ...locked.map((a) => _buildAchievementCard(context, a, stats, false)),
        ],
      ],
    );
  }

  Widget _buildCategoryAchievements(
    BuildContext context,
    _AchievementStats stats,
    AchievementType type,
  ) {
    final achievements = Achievements.all.where((a) => a.type == type).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: achievements.map((a) {
        final isUnlocked = _isAchievementUnlocked(a, stats);
        return _buildAchievementCard(context, a, stats, isUnlocked);
      }).toList(),
    );
  }

  Widget _buildSpecialAchievements(BuildContext context, _AchievementStats stats) {
    final achievements = Achievements.all
        .where((a) => a.type == AchievementType.special || a.type == AchievementType.mood)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: achievements.map((a) {
        final isUnlocked = _isAchievementUnlocked(a, stats);
        return _buildAchievementCard(context, a, stats, isUnlocked);
      }).toList(),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, int count) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementCard(
    BuildContext context,
    Achievement achievement,
    _AchievementStats stats,
    bool isUnlocked,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final progress = _getAchievementProgress(achievement, stats);
    final progressText = _getProgressText(achievement, stats);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUnlocked
              ? AppColors.moodExcellent.withOpacity(0.5)
              : (isDark ? AppColors.dividerDark : AppColors.dividerLight),
          width: isUnlocked ? 2 : 1,
        ),
        boxShadow: isUnlocked
            ? [
                BoxShadow(
                  color: AppColors.moodExcellent.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showAchievementDetails(context, achievement, stats, isUnlocked),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icon/Emoji
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: isUnlocked
                        ? AppColors.moodExcellent.withOpacity(0.2)
                        : (isDark ? Colors.black12 : Colors.grey[100]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      achievement.icon,
                      style: TextStyle(
                        fontSize: 28,
                        color: isUnlocked ? null : Colors.grey,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              achievement.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isUnlocked ? null : (isDark ? Colors.grey : Colors.grey[600]),
                              ),
                            ),
                          ),
                          if (isUnlocked)
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.moodExcellent,
                              size: 20,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        achievement.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                      if (!isUnlocked && progress > 0) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor: isDark ? Colors.black12 : Colors.grey[200],
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.primary.withOpacity(0.7),
                                  ),
                                  minHeight: 6,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              progressText,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getProgressText(Achievement achievement, _AchievementStats stats) {
    switch (achievement.type) {
      case AchievementType.entries:
        return '${stats.totalEntries}/${achievement.threshold}';
      case AchievementType.streak:
        return '${stats.currentStreak}/${achievement.threshold}';
      case AchievementType.words:
        return '${_formatNumber(stats.totalWords)}/${_formatNumber(achievement.threshold)}';
      default:
        return '';
    }
  }

  void _showAchievementDetails(
    BuildContext context,
    Achievement achievement,
    _AchievementStats stats,
    bool isUnlocked,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final progress = _getAchievementProgress(achievement, stats);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            // Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: isUnlocked
                    ? AppColors.moodExcellent.withOpacity(0.2)
                    : (isDark ? Colors.black12 : Colors.grey[100]),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  achievement.icon,
                  style: const TextStyle(fontSize: 40),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Title
            Text(
              achievement.title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            // Description
            Text(
              achievement.description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Status
            if (isUnlocked)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.moodExcellent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, color: AppColors.moodExcellent),
                    const SizedBox(width: 8),
                    Text(
                      'Achievement Unlocked!',
                      style: TextStyle(
                        color: AppColors.moodExcellent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              )
            else
              Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: isDark ? Colors.black12 : Colors.grey[200],
                      valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                      minHeight: 10,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(progress * 100).toInt()}% Complete',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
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

class _AchievementStats {
  final int totalEntries;
  final int currentStreak;
  final int longestStreak;
  final int totalWords;
  final bool hasNightOwl;
  final bool hasEarlyBird;

  _AchievementStats({
    required this.totalEntries,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalWords,
    required this.hasNightOwl,
    required this.hasEarlyBird,
  });
}
