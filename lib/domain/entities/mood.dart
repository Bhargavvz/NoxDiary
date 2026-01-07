import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

class Mood extends Equatable {
  final int level; // 1-5
  final String emoji;
  final String label;

  const Mood({
    required this.level,
    required this.emoji,
    required this.label,
  });

  // Predefined moods
  static const Mood excellent = Mood(
    level: 5,
    emoji: '😄',
    label: 'Excellent',
  );

  static const Mood good = Mood(
    level: 4,
    emoji: '🙂',
    label: 'Good',
  );

  static const Mood neutral = Mood(
    level: 3,
    emoji: '😐',
    label: 'Neutral',
  );

  static const Mood bad = Mood(
    level: 2,
    emoji: '😔',
    label: 'Bad',
  );

  static const Mood terrible = Mood(
    level: 1,
    emoji: '😢',
    label: 'Terrible',
  );

  static const List<Mood> allMoods = [
    excellent,
    good,
    neutral,
    bad,
    terrible,
  ];

  static Mood fromLevel(int level) {
    switch (level) {
      case 5:
        return excellent;
      case 4:
        return good;
      case 3:
        return neutral;
      case 2:
        return bad;
      case 1:
        return terrible;
      default:
        return neutral;
    }
  }

  Color get color => AppColors.getMoodColor(level);
  
  int get colorValue => color.value;

  Map<String, dynamic> toJson() {
    return {
      'level': level,
      'emoji': emoji,
      'label': label,
    };
  }

  factory Mood.fromJson(Map<String, dynamic> json) {
    return Mood(
      level: json['level'] as int,
      emoji: json['emoji'] as String,
      label: json['label'] as String,
    );
  }

  @override
  List<Object?> get props => [level, emoji, label];
}

