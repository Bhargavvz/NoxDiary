import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/utils/date_time_utils.dart';

// Streak state model
class StreakState {
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastEntryDate;
  final int totalEntries;
  final int totalWords;
  final Map<String, int> weeklyActivity; // day -> entry count
  final Map<String, int> monthlyActivity; // date -> entry count
  final bool isLoading;

  const StreakState({
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastEntryDate,
    this.totalEntries = 0,
    this.totalWords = 0,
    this.weeklyActivity = const {},
    this.monthlyActivity = const {},
    this.isLoading = true,
  });

  bool get hasWrittenToday {
    if (lastEntryDate == null) return false;
    return DateTimeUtils.isSameDay(lastEntryDate!, DateTime.now());
  }

  bool get streakAtRisk {
    if (lastEntryDate == null) return false;
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return DateTimeUtils.isSameDay(lastEntryDate!, yesterday) && !hasWrittenToday;
  }

  int get daysUntilStreakLost {
    if (lastEntryDate == null) return 0;
    if (hasWrittenToday) return 2; // Today + tomorrow
    final daysSince = DateTime.now().difference(lastEntryDate!).inDays;
    return daysSince >= 1 ? 0 : 1;
  }

  double get weeklyCompletionRate {
    if (weeklyActivity.isEmpty) return 0;
    final daysWithEntries = weeklyActivity.values.where((c) => c > 0).length;
    return daysWithEntries / 7;
  }

  StreakState copyWith({
    int? currentStreak,
    int? longestStreak,
    DateTime? lastEntryDate,
    int? totalEntries,
    int? totalWords,
    Map<String, int>? weeklyActivity,
    Map<String, int>? monthlyActivity,
    bool? isLoading,
  }) {
    return StreakState(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastEntryDate: lastEntryDate ?? this.lastEntryDate,
      totalEntries: totalEntries ?? this.totalEntries,
      totalWords: totalWords ?? this.totalWords,
      weeklyActivity: weeklyActivity ?? this.weeklyActivity,
      monthlyActivity: monthlyActivity ?? this.monthlyActivity,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// Streak notifier
class StreakNotifier extends StateNotifier<StreakState> {
  late Box<String> _streakBox;

  StreakNotifier() : super(const StreakState()) {
    _init();
  }

  Future<void> _init() async {
    _streakBox = await Hive.openBox<String>('streaks');
    await _loadStreakData();
  }

  Future<void> _loadStreakData() async {
    try {
      final streakData = _streakBox.get('streak_data');
      if (streakData != null) {
        final data = jsonDecode(streakData) as Map<String, dynamic>;
        
        state = state.copyWith(
          currentStreak: data['currentStreak'] as int? ?? 0,
          longestStreak: data['longestStreak'] as int? ?? 0,
          lastEntryDate: data['lastEntryDate'] != null
              ? DateTime.parse(data['lastEntryDate'] as String)
              : null,
          totalEntries: data['totalEntries'] as int? ?? 0,
          totalWords: data['totalWords'] as int? ?? 0,
          weeklyActivity: (data['weeklyActivity'] as Map<String, dynamic>?)
                  ?.map((k, v) => MapEntry(k, v as int)) ??
              {},
          monthlyActivity: (data['monthlyActivity'] as Map<String, dynamic>?)
                  ?.map((k, v) => MapEntry(k, v as int)) ??
              {},
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }

      // Check if streak should be reset
      _checkStreakValidity();
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> _saveStreakData() async {
    final data = {
      'currentStreak': state.currentStreak,
      'longestStreak': state.longestStreak,
      'lastEntryDate': state.lastEntryDate?.toIso8601String(),
      'totalEntries': state.totalEntries,
      'totalWords': state.totalWords,
      'weeklyActivity': state.weeklyActivity,
      'monthlyActivity': state.monthlyActivity,
    };
    await _streakBox.put('streak_data', jsonEncode(data));
  }

  void _checkStreakValidity() {
    if (state.lastEntryDate == null) return;

    final now = DateTime.now();
    final daysSinceLastEntry = now.difference(state.lastEntryDate!).inDays;

    // If more than 1 day has passed without an entry, reset streak
    if (daysSinceLastEntry > 1) {
      state = state.copyWith(currentStreak: 0);
      _saveStreakData();
    }
  }

  Future<void> recordEntry({required int wordCount}) async {
    final now = DateTime.now();
    final today = DateTimeUtils.dateOnly(now);
    final todayKey = today.toIso8601String().split('T')[0];

    // Update weekly activity
    final weeklyActivity = Map<String, int>.from(state.weeklyActivity);
    weeklyActivity[todayKey] = (weeklyActivity[todayKey] ?? 0) + 1;

    // Keep only last 7 days
    final sevenDaysAgo = now.subtract(const Duration(days: 7));
    weeklyActivity.removeWhere((key, _) {
      final date = DateTime.parse(key);
      return date.isBefore(sevenDaysAgo);
    });

    // Update monthly activity
    final monthlyActivity = Map<String, int>.from(state.monthlyActivity);
    monthlyActivity[todayKey] = (monthlyActivity[todayKey] ?? 0) + 1;

    // Keep only last 30 days
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    monthlyActivity.removeWhere((key, _) {
      final date = DateTime.parse(key);
      return date.isBefore(thirtyDaysAgo);
    });

    // Calculate streak
    int newStreak = state.currentStreak;
    if (state.lastEntryDate == null) {
      // First entry ever
      newStreak = 1;
    } else if (!state.hasWrittenToday) {
      // Haven't written today yet
      final yesterday = now.subtract(const Duration(days: 1));
      if (DateTimeUtils.isSameDay(state.lastEntryDate!, yesterday)) {
        // Last entry was yesterday, continue streak
        newStreak = state.currentStreak + 1;
      } else if (DateTimeUtils.isSameDay(state.lastEntryDate!, today)) {
        // Already wrote today, keep streak
        newStreak = state.currentStreak;
      } else {
        // Streak broken, start new one
        newStreak = 1;
      }
    }

    final newLongest = newStreak > state.longestStreak ? newStreak : state.longestStreak;

    state = state.copyWith(
      currentStreak: newStreak,
      longestStreak: newLongest,
      lastEntryDate: now,
      totalEntries: state.totalEntries + 1,
      totalWords: state.totalWords + wordCount,
      weeklyActivity: weeklyActivity,
      monthlyActivity: monthlyActivity,
    );

    await _saveStreakData();
  }

  Future<void> updateWordCount(int additionalWords) async {
    state = state.copyWith(
      totalWords: state.totalWords + additionalWords,
    );
    await _saveStreakData();
  }

  Future<void> decrementEntry() async {
    if (state.totalEntries > 0) {
      state = state.copyWith(
        totalEntries: state.totalEntries - 1,
      );
      await _saveStreakData();
    }
  }

  Future<void> resetStreak() async {
    state = state.copyWith(
      currentStreak: 0,
      lastEntryDate: null,
    );
    await _saveStreakData();
  }

  Future<void> resetAllStats() async {
    state = const StreakState(isLoading: false);
    await _streakBox.delete('streak_data');
  }

  Map<int, int> getHourlyDistribution(List<DateTime> entryTimes) {
    final distribution = <int, int>{};
    for (int i = 0; i < 24; i++) {
      distribution[i] = 0;
    }
    for (final time in entryTimes) {
      distribution[time.hour] = (distribution[time.hour] ?? 0) + 1;
    }
    return distribution;
  }

  String getMostProductiveTime(List<DateTime> entryTimes) {
    final distribution = getHourlyDistribution(entryTimes);
    int maxHour = 0;
    int maxCount = 0;
    distribution.forEach((hour, count) {
      if (count > maxCount) {
        maxCount = count;
        maxHour = hour;
      }
    });

    if (maxHour < 6) return 'Night Owl 🦉';
    if (maxHour < 12) return 'Early Bird 🌅';
    if (maxHour < 18) return 'Afternoon Writer ☀️';
    return 'Evening Journaler 🌙';
  }
}

// Providers
final streakProvider = StateNotifierProvider<StreakNotifier, StreakState>((ref) {
  return StreakNotifier();
});

// Derived providers
final currentStreakProvider = Provider<int>((ref) {
  return ref.watch(streakProvider).currentStreak;
});

final longestStreakProvider = Provider<int>((ref) {
  return ref.watch(streakProvider).longestStreak;
});

final hasWrittenTodayProvider = Provider<bool>((ref) {
  return ref.watch(streakProvider).hasWrittenToday;
});

final streakAtRiskProvider = Provider<bool>((ref) {
  return ref.watch(streakProvider).streakAtRisk;
});

final weeklyActivityProvider = Provider<Map<String, int>>((ref) {
  return ref.watch(streakProvider).weeklyActivity;
});

final totalStatsProvider = Provider<Map<String, int>>((ref) {
  final state = ref.watch(streakProvider);
  return {
    'totalEntries': state.totalEntries,
    'totalWords': state.totalWords,
    'currentStreak': state.currentStreak,
    'longestStreak': state.longestStreak,
  };
});
