import 'package:equatable/equatable.dart';

/// Categories for diary entry reflection
class ReflectionCategory extends Equatable {
  final String id;
  final String name;
  final String emoji;
  final String description;
  final int colorValue;

  const ReflectionCategory({
    required this.id,
    required this.name,
    required this.emoji,
    required this.description,
    required this.colorValue,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'emoji': emoji,
      'description': description,
      'colorValue': colorValue,
    };
  }

  factory ReflectionCategory.fromJson(Map<String, dynamic> json) {
    return ReflectionCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      emoji: json['emoji'] as String,
      description: json['description'] as String,
      colorValue: json['colorValue'] as int,
    );
  }

  @override
  List<Object?> get props => [id, name, emoji, description, colorValue];
}

/// Predefined reflection categories
class ReflectionCategories {
  static const List<ReflectionCategory> defaultCategories = [
    ReflectionCategory(
      id: 'growth',
      name: 'Personal Growth',
      emoji: '🌱',
      description: 'Learning, self-improvement, and personal development',
      colorValue: 0xFF4CAF50,
    ),
    ReflectionCategory(
      id: 'relationships',
      name: 'Relationships',
      emoji: '💕',
      description: 'Connections with family, friends, and loved ones',
      colorValue: 0xFFE91E63,
    ),
    ReflectionCategory(
      id: 'achievements',
      name: 'Achievements',
      emoji: '🏆',
      description: 'Goals accomplished and milestones reached',
      colorValue: 0xFFFFD700,
    ),
    ReflectionCategory(
      id: 'health',
      name: 'Health & Wellness',
      emoji: '💪',
      description: 'Physical and mental health improvements',
      colorValue: 0xFF2196F3,
    ),
    ReflectionCategory(
      id: 'creativity',
      name: 'Creativity',
      emoji: '🎨',
      description: 'Creative expression and artistic endeavors',
      colorValue: 0xFF9C27B0,
    ),
    ReflectionCategory(
      id: 'career',
      name: 'Career & Work',
      emoji: '💼',
      description: 'Professional development and work accomplishments',
      colorValue: 0xFF607D8B,
    ),
    ReflectionCategory(
      id: 'adventure',
      name: 'Adventure',
      emoji: '🌍',
      description: 'New experiences, travel, and exploration',
      colorValue: 0xFFFF5722,
    ),
    ReflectionCategory(
      id: 'mindfulness',
      name: 'Mindfulness',
      emoji: '🧘',
      description: 'Peace of mind, meditation, and inner calm',
      colorValue: 0xFF00BCD4,
    ),
    ReflectionCategory(
      id: 'gratitude',
      name: 'Gratitude',
      emoji: '🙏',
      description: 'Things you\'re thankful for',
      colorValue: 0xFFFF9800,
    ),
    ReflectionCategory(
      id: 'lessons',
      name: 'Life Lessons',
      emoji: '📚',
      description: 'Wisdom gained from experiences',
      colorValue: 0xFF795548,
    ),
  ];

  static ReflectionCategory? getById(String id) {
    try {
      return defaultCategories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  static ReflectionCategory? getByName(String name) {
    try {
      return defaultCategories.firstWhere(
        (c) => c.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Represents a positive moment or highlight
class PositiveMoment {
  final String id;
  final String entryId;
  final String description;
  final String? categoryId;
  final DateTime timestamp;
  final int impactLevel; // 1-5 scale

  const PositiveMoment({
    required this.id,
    required this.entryId,
    required this.description,
    this.categoryId,
    required this.timestamp,
    this.impactLevel = 3,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'entryId': entryId,
      'description': description,
      'categoryId': categoryId,
      'timestamp': timestamp.toIso8601String(),
      'impactLevel': impactLevel,
    };
  }

  factory PositiveMoment.fromJson(Map<String, dynamic> json) {
    return PositiveMoment(
      id: json['id'] as String,
      entryId: json['entryId'] as String,
      description: json['description'] as String,
      categoryId: json['categoryId'] as String?,
      timestamp: DateTime.parse(json['timestamp'] as String),
      impactLevel: json['impactLevel'] as int? ?? 3,
    );
  }

  ReflectionCategory? get category {
    if (categoryId == null) return null;
    return ReflectionCategories.getById(categoryId!);
  }
}

/// Summary of positive reflections for analytics
class PositiveReflectionSummary {
  final int totalPositiveMoments;
  final Map<String, int> categoryCounts;
  final double averageImpact;
  final List<PositiveMoment> topMoments;
  final String? dominantCategory;

  const PositiveReflectionSummary({
    required this.totalPositiveMoments,
    required this.categoryCounts,
    required this.averageImpact,
    required this.topMoments,
    this.dominantCategory,
  });

  factory PositiveReflectionSummary.empty() {
    return const PositiveReflectionSummary(
      totalPositiveMoments: 0,
      categoryCounts: {},
      averageImpact: 0,
      topMoments: [],
    );
  }

  factory PositiveReflectionSummary.fromMoments(List<PositiveMoment> moments) {
    if (moments.isEmpty) return PositiveReflectionSummary.empty();

    final categoryCounts = <String, int>{};
    double totalImpact = 0;

    for (final moment in moments) {
      if (moment.categoryId != null) {
        categoryCounts[moment.categoryId!] =
            (categoryCounts[moment.categoryId!] ?? 0) + 1;
      }
      totalImpact += moment.impactLevel;
    }

    // Find dominant category
    String? dominantCategory;
    int maxCount = 0;
    categoryCounts.forEach((category, count) {
      if (count > maxCount) {
        maxCount = count;
        dominantCategory = category;
      }
    });

    // Get top moments (highest impact)
    final sortedMoments = List<PositiveMoment>.from(moments)
      ..sort((a, b) => b.impactLevel.compareTo(a.impactLevel));
    final topMoments = sortedMoments.take(5).toList();

    return PositiveReflectionSummary(
      totalPositiveMoments: moments.length,
      categoryCounts: categoryCounts,
      averageImpact: totalImpact / moments.length,
      topMoments: topMoments,
      dominantCategory: dominantCategory,
    );
  }
}
