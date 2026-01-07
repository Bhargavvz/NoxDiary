import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../domain/entities/achievement.dart';
import '../../diary/providers/diary_provider.dart';

// Achievement state
class AchievementState {
  final List<Achievement> achievements;
  final List<Achievement> recentlyUnlocked;
  final bool isLoading;

  const AchievementState({
    this.achievements = const [],
    this.recentlyUnlocked = const [],
    this.isLoading = true,
  });

  int get unlockedCount => achievements.where((a) => a.isUnlocked).length;
  int get totalCount => achievements.length;
  double get progressPercentage => totalCount > 0 ? unlockedCount / totalCount : 0;

  List<Achievement> get entriesAchievements =>
      achievements.where((a) => a.type == AchievementType.entries).toList();

  List<Achievement> get streakAchievements =>
      achievements.where((a) => a.type == AchievementType.streak).toList();

  List<Achievement> get wordsAchievements =>
      achievements.where((a) => a.type == AchievementType.words).toList();

  List<Achievement> get moodAchievements =>
      achievements.where((a) => a.type == AchievementType.mood).toList();

  List<Achievement> get specialAchievements =>
      achievements.where((a) => a.type == AchievementType.special).toList();

  AchievementState copyWith({
    List<Achievement>? achievements,
    List<Achievement>? recentlyUnlocked,
    bool? isLoading,
  }) {
    return AchievementState(
      achievements: achievements ?? this.achievements,
      recentlyUnlocked: recentlyUnlocked ?? this.recentlyUnlocked,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// Achievement notifier
class AchievementNotifier extends StateNotifier<AchievementState> {
  final Ref ref;
  late Box<String> _achievementBox;

  AchievementNotifier(this.ref) : super(const AchievementState()) {
    _init();
  }

  Future<void> _init() async {
    _achievementBox = await Hive.openBox<String>('achievements');
    await _loadAchievements();
  }

  Future<void> _loadAchievements() async {
    try {
      // Get unlocked achievement data from storage
      final unlockedData = _achievementBox.get('unlocked_achievements');
      final Map<String, DateTime> unlockedMap = {};

      if (unlockedData != null) {
        final decoded = jsonDecode(unlockedData) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          unlockedMap[key] = DateTime.parse(value as String);
        });
      }

      // Merge with predefined achievements
      final achievements = Achievements.all.map((achievement) {
        final unlockedAt = unlockedMap[achievement.id];
        if (unlockedAt != null) {
          return achievement.copyWith(
            isUnlocked: true,
            unlockedAt: unlockedAt,
          );
        }
        return achievement;
      }).toList();

      state = state.copyWith(
        achievements: achievements,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        achievements: Achievements.all,
        isLoading: false,
      );
    }
  }

  Future<void> _saveUnlockedAchievements() async {
    final unlockedMap = <String, String>{};
    for (final achievement in state.achievements) {
      if (achievement.isUnlocked && achievement.unlockedAt != null) {
        unlockedMap[achievement.id] = achievement.unlockedAt!.toIso8601String();
      }
    }
    await _achievementBox.put('unlocked_achievements', jsonEncode(unlockedMap));
  }

  Future<List<Achievement>> checkAndUnlockAchievements({
    required int totalEntries,
    required int currentStreak,
    required int totalWords,
    required Map<String, int> moodCounts,
  }) async {
    final newlyUnlocked = <Achievement>[];
    final updatedAchievements = state.achievements.map((achievement) {
      if (achievement.isUnlocked) return achievement;

      bool shouldUnlock = false;

      switch (achievement.type) {
        case AchievementType.entries:
          shouldUnlock = totalEntries >= achievement.threshold;
          break;
        case AchievementType.streak:
          shouldUnlock = currentStreak >= achievement.threshold;
          break;
        case AchievementType.words:
          shouldUnlock = totalWords >= achievement.threshold;
          break;
        case AchievementType.mood:
          shouldUnlock = _checkMoodAchievement(achievement.id, moodCounts);
          break;
        case AchievementType.special:
          shouldUnlock = _checkSpecialAchievement(achievement.id, totalEntries);
          break;
      }

      if (shouldUnlock) {
        final unlocked = achievement.copyWith(
          isUnlocked: true,
          unlockedAt: DateTime.now(),
        );
        newlyUnlocked.add(unlocked);
        return unlocked;
      }

      return achievement;
    }).toList();

    if (newlyUnlocked.isNotEmpty) {
      state = state.copyWith(
        achievements: updatedAchievements,
        recentlyUnlocked: newlyUnlocked,
      );
      await _saveUnlockedAchievements();
    }

    return newlyUnlocked;
  }

  bool _checkMoodAchievement(String achievementId, Map<String, int> moodCounts) {
    switch (achievementId) {
      case 'mood_tracker':
        // Tracked mood for 30 entries
        final totalMoods = moodCounts.values.fold(0, (sum, count) => sum + count);
        return totalMoods >= 30;
      case 'mood_variety':
        // Used all mood types at least once
        return moodCounts.length >= 5;
      case 'positive_vibes':
        // 10 consecutive positive mood entries
        final positiveCount = (moodCounts['awesome'] ?? 0) + (moodCounts['good'] ?? 0);
        return positiveCount >= 10;
      default:
        return false;
    }
  }

  bool _checkSpecialAchievement(String achievementId, int totalEntries) {
    final now = DateTime.now();

    switch (achievementId) {
      case 'night_owl':
        // Write entry between midnight and 4am (checked at entry creation)
        return now.hour >= 0 && now.hour < 4;
      case 'early_bird':
        // Write entry between 5am and 7am (checked at entry creation)
        return now.hour >= 5 && now.hour < 7;
      case 'new_year':
        // Write entry on January 1st
        return now.month == 1 && now.day == 1 && totalEntries > 0;
      case 'anniversary':
        // Write entry exactly one year after first entry
        // This would need first entry date comparison
        return false;
      default:
        return false;
    }
  }

  void unlockSpecialAchievement(String achievementId) {
    final index = state.achievements.indexWhere((a) => a.id == achievementId);
    if (index == -1) return;

    final achievement = state.achievements[index];
    if (achievement.isUnlocked) return;

    final unlocked = achievement.copyWith(
      isUnlocked: true,
      unlockedAt: DateTime.now(),
    );

    final updatedAchievements = [...state.achievements];
    updatedAchievements[index] = unlocked;

    state = state.copyWith(
      achievements: updatedAchievements,
      recentlyUnlocked: [unlocked],
    );

    _saveUnlockedAchievements();
  }

  void clearRecentlyUnlocked() {
    state = state.copyWith(recentlyUnlocked: []);
  }

  int getProgressForAchievement(
    Achievement achievement, {
    required int totalEntries,
    required int currentStreak,
    required int totalWords,
    required Map<String, int> moodCounts,
  }) {
    if (achievement.isUnlocked) return achievement.threshold;

    switch (achievement.type) {
      case AchievementType.entries:
        return totalEntries.clamp(0, achievement.threshold);
      case AchievementType.streak:
        return currentStreak.clamp(0, achievement.threshold);
      case AchievementType.words:
        return totalWords.clamp(0, achievement.threshold);
      case AchievementType.mood:
        final totalMoods = moodCounts.values.fold(0, (sum, count) => sum + count);
        return totalMoods.clamp(0, achievement.threshold);
      case AchievementType.special:
        return 0; // Special achievements are binary
    }
  }

  Future<void> resetAllAchievements() async {
    final resetAchievements = state.achievements.map((a) {
      return a.copyWith(isUnlocked: false, unlockedAt: null);
    }).toList();

    state = state.copyWith(
      achievements: resetAchievements,
      recentlyUnlocked: [],
    );

    await _achievementBox.delete('unlocked_achievements');
  }
}

// Providers
final achievementProvider =
    StateNotifierProvider<AchievementNotifier, AchievementState>((ref) {
  return AchievementNotifier(ref);
});

// Derived providers
final unlockedAchievementsProvider = Provider<List<Achievement>>((ref) {
  return ref
      .watch(achievementProvider)
      .achievements
      .where((a) => a.isUnlocked)
      .toList();
});

final lockedAchievementsProvider = Provider<List<Achievement>>((ref) {
  return ref
      .watch(achievementProvider)
      .achievements
      .where((a) => !a.isUnlocked)
      .toList();
});

final achievementProgressProvider = Provider<double>((ref) {
  final state = ref.watch(achievementProvider);
  return state.progressPercentage;
});

final recentlyUnlockedProvider = Provider<List<Achievement>>((ref) {
  return ref.watch(achievementProvider).recentlyUnlocked;
});

// Achievement stats provider
final achievementStatsProvider = Provider<Map<String, dynamic>>((ref) {
  final state = ref.watch(achievementProvider);

  return {
    'total': state.totalCount,
    'unlocked': state.unlockedCount,
    'progress': state.progressPercentage,
    'entriesUnlocked': state.entriesAchievements.where((a) => a.isUnlocked).length,
    'entriesTotal': state.entriesAchievements.length,
    'streakUnlocked': state.streakAchievements.where((a) => a.isUnlocked).length,
    'streakTotal': state.streakAchievements.length,
    'wordsUnlocked': state.wordsAchievements.where((a) => a.isUnlocked).length,
    'wordsTotal': state.wordsAchievements.length,
    'moodUnlocked': state.moodAchievements.where((a) => a.isUnlocked).length,
    'moodTotal': state.moodAchievements.length,
    'specialUnlocked': state.specialAchievements.where((a) => a.isUnlocked).length,
    'specialTotal': state.specialAchievements.length,
  };
});
