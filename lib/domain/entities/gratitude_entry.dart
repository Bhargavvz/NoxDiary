import 'package:equatable/equatable.dart';

/// Represents a gratitude journal entry
class GratitudeEntry extends Equatable {
  final String id;
  final DateTime date;
  final List<String> gratitudeItems; // 3-5 things grateful for
  final String? reflection; // Optional extended reflection
  final String? mood; // Optional mood associated with gratitude
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;

  const GratitudeEntry({
    required this.id,
    required this.date,
    required this.gratitudeItems,
    this.reflection,
    this.mood,
    this.isCompleted = false,
    required this.createdAt,
    required this.updatedAt,
  });

  GratitudeEntry copyWith({
    String? id,
    DateTime? date,
    List<String>? gratitudeItems,
    String? reflection,
    String? mood,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return GratitudeEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      gratitudeItems: gratitudeItems ?? this.gratitudeItems,
      reflection: reflection ?? this.reflection,
      mood: mood ?? this.mood,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'gratitudeItems': gratitudeItems,
      'reflection': reflection,
      'mood': mood,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory GratitudeEntry.fromJson(Map<String, dynamic> json) {
    return GratitudeEntry(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      gratitudeItems: List<String>.from(json['gratitudeItems'] as List),
      reflection: json['reflection'] as String?,
      mood: json['mood'] as String?,
      isCompleted: json['isCompleted'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  /// Check if entry has minimum required items
  bool get hasMinimumItems => gratitudeItems.length >= 3;

  /// Get the number of items
  int get itemCount => gratitudeItems.length;

  @override
  List<Object?> get props => [
        id,
        date,
        gratitudeItems,
        reflection,
        mood,
        isCompleted,
        createdAt,
        updatedAt,
      ];
}

/// Predefined gratitude prompts to help users
class GratitudePrompts {
  static const List<String> dailyPrompts = [
    "What made you smile today?",
    "Who are you grateful to have in your life?",
    "What's a simple pleasure you enjoyed today?",
    "What's something you're looking forward to?",
    "What's a skill or ability you're thankful for?",
    "What's something beautiful you noticed today?",
    "Who helped you recently?",
    "What's a challenge that taught you something?",
    "What technology made your life easier today?",
    "What's a memory that makes you happy?",
  ];

  static const List<String> categories = [
    "🏠 Home & Family",
    "💼 Work & Career",
    "💪 Health & Wellness",
    "👥 Relationships",
    "🎯 Personal Growth",
    "🌍 Nature & Environment",
    "🎨 Creativity & Hobbies",
    "📚 Learning & Knowledge",
    "🙏 Spiritual & Mindfulness",
    "🎉 Fun & Entertainment",
  ];

  static String getRandomPrompt() {
    final random = DateTime.now().millisecond % dailyPrompts.length;
    return dailyPrompts[random];
  }

  static List<String> getTodaysPrompts() {
    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    return [
      dailyPrompts[dayOfYear % dailyPrompts.length],
      dailyPrompts[(dayOfYear + 3) % dailyPrompts.length],
      dailyPrompts[(dayOfYear + 7) % dailyPrompts.length],
    ];
  }
}
