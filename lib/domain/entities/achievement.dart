import 'package:equatable/equatable.dart';

class Achievement extends Equatable {
  final String id;
  final String title;
  final String description;
  final String icon;
  final AchievementType type;
  final int threshold;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.type,
    required this.threshold,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    String? icon,
    AchievementType? type,
    int? threshold,
    bool? isUnlocked,
    DateTime? unlockedAt,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      threshold: threshold ?? this.threshold,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'type': type.name,
      'threshold': threshold,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      type: AchievementType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => AchievementType.entries,
      ),
      threshold: json['threshold'] as int,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      unlockedAt: json['unlockedAt'] != null
          ? DateTime.parse(json['unlockedAt'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        icon,
        type,
        threshold,
        isUnlocked,
        unlockedAt,
      ];
}

enum AchievementType {
  entries,
  streak,
  words,
  mood,
  special,
}

// Predefined achievements
class Achievements {
  static const List<Achievement> all = [
    // Entry achievements
    Achievement(
      id: 'first_entry',
      title: 'First Steps',
      description: 'Write your first diary entry',
      icon: '✨',
      type: AchievementType.entries,
      threshold: 1,
    ),
    Achievement(
      id: 'entries_10',
      title: 'Getting Started',
      description: 'Write 10 diary entries',
      icon: '📝',
      type: AchievementType.entries,
      threshold: 10,
    ),
    Achievement(
      id: 'entries_50',
      title: 'Dedicated Writer',
      description: 'Write 50 diary entries',
      icon: '📖',
      type: AchievementType.entries,
      threshold: 50,
    ),
    Achievement(
      id: 'entries_100',
      title: 'Prolific Author',
      description: 'Write 100 diary entries',
      icon: '📚',
      type: AchievementType.entries,
      threshold: 100,
    ),
    Achievement(
      id: 'entries_365',
      title: 'Master Storyteller',
      description: 'Write 365 diary entries',
      icon: '🏆',
      type: AchievementType.entries,
      threshold: 365,
    ),

    // Streak achievements
    Achievement(
      id: 'streak_7',
      title: 'Week Warrior',
      description: 'Maintain a 7-day writing streak',
      icon: '🔥',
      type: AchievementType.streak,
      threshold: 7,
    ),
    Achievement(
      id: 'streak_30',
      title: 'Monthly Master',
      description: 'Maintain a 30-day writing streak',
      icon: '🌟',
      type: AchievementType.streak,
      threshold: 30,
    ),
    Achievement(
      id: 'streak_100',
      title: 'Century Club',
      description: 'Maintain a 100-day writing streak',
      icon: '💎',
      type: AchievementType.streak,
      threshold: 100,
    ),
    Achievement(
      id: 'streak_365',
      title: 'Year of Reflection',
      description: 'Maintain a 365-day writing streak',
      icon: '👑',
      type: AchievementType.streak,
      threshold: 365,
    ),

    // Word achievements
    Achievement(
      id: 'words_1000',
      title: 'Word Smith',
      description: 'Write 1,000 words total',
      icon: '✍️',
      type: AchievementType.words,
      threshold: 1000,
    ),
    Achievement(
      id: 'words_10000',
      title: 'Novelist',
      description: 'Write 10,000 words total',
      icon: '📰',
      type: AchievementType.words,
      threshold: 10000,
    ),
    Achievement(
      id: 'words_50000',
      title: 'Epic Writer',
      description: 'Write 50,000 words total',
      icon: '🎭',
      type: AchievementType.words,
      threshold: 50000,
    ),

    // Special achievements
    Achievement(
      id: 'night_owl',
      title: 'Night Owl',
      description: 'Write an entry after midnight',
      icon: '🦉',
      type: AchievementType.special,
      threshold: 1,
    ),
    Achievement(
      id: 'early_bird',
      title: 'Early Bird',
      description: 'Write an entry before 6 AM',
      icon: '🐦',
      type: AchievementType.special,
      threshold: 1,
    ),
    Achievement(
      id: 'mood_tracker',
      title: 'Mood Master',
      description: 'Track your mood for 30 consecutive days',
      icon: '🎭',
      type: AchievementType.mood,
      threshold: 30,
    ),
  ];
}
