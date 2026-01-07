import 'package:equatable/equatable.dart';

import 'mood.dart';
import 'tag.dart';
import 'media_attachment.dart';

class DiaryEntry extends Equatable {
  final String id;
  final String title;
  final String content; // Rich text / Markdown content (encrypted)
  final String plainContent; // Plain text for search (encrypted)
  final DateTime createdAt;
  final DateTime updatedAt;
  final Mood? mood;
  final List<Tag> tags;
  final List<MediaAttachment> mediaAttachments;
  final bool isFavorite;
  final bool isEncrypted;
  final int? backgroundColor;
  final String? location;
  final String? weather;

  const DiaryEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.plainContent,
    required this.createdAt,
    required this.updatedAt,
    this.mood,
    this.tags = const [],
    this.mediaAttachments = const [],
    this.isFavorite = false,
    this.isEncrypted = true,
    this.backgroundColor,
    this.location,
    this.weather,
  });

  DiaryEntry copyWith({
    String? id,
    String? title,
    String? content,
    String? plainContent,
    DateTime? createdAt,
    DateTime? updatedAt,
    Mood? mood,
    List<Tag>? tags,
    List<MediaAttachment>? mediaAttachments,
    bool? isFavorite,
    bool? isEncrypted,
    int? backgroundColor,
    String? location,
    String? weather,
  }) {
    return DiaryEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      plainContent: plainContent ?? this.plainContent,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      mood: mood ?? this.mood,
      tags: tags ?? this.tags,
      mediaAttachments: mediaAttachments ?? this.mediaAttachments,
      isFavorite: isFavorite ?? this.isFavorite,
      isEncrypted: isEncrypted ?? this.isEncrypted,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      location: location ?? this.location,
      weather: weather ?? this.weather,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'plainContent': plainContent,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'mood': mood?.toJson(),
      'tags': tags.map((t) => t.toJson()).toList(),
      'mediaAttachments': mediaAttachments.map((m) => m.toJson()).toList(),
      'isFavorite': isFavorite,
      'isEncrypted': isEncrypted,
      'backgroundColor': backgroundColor,
      'location': location,
      'weather': weather,
    };
  }

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      plainContent: json['plainContent'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      mood: json['mood'] != null 
          ? Mood.fromJson(json['mood'] as Map<String, dynamic>) 
          : null,
      tags: (json['tags'] as List<dynamic>?)
              ?.map((t) => Tag.fromJson(t as Map<String, dynamic>))
              .toList() ??
          [],
      mediaAttachments: (json['mediaAttachments'] as List<dynamic>?)
              ?.map((m) => MediaAttachment.fromJson(m as Map<String, dynamic>))
              .toList() ??
          [],
      isFavorite: json['isFavorite'] as bool? ?? false,
      isEncrypted: json['isEncrypted'] as bool? ?? true,
      backgroundColor: json['backgroundColor'] as int?,
      location: json['location'] as String?,
      weather: json['weather'] as String?,
    );
  }

  /// Check if entry has any content
  bool get hasContent => title.isNotEmpty || plainContent.isNotEmpty;

  /// Get word count
  int get wordCount {
    if (plainContent.isEmpty) return 0;
    return plainContent.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).length;
  }

  /// Get character count
  int get characterCount => plainContent.length;

  /// Get reading time in minutes
  int get readingTimeMinutes {
    const wordsPerMinute = 200;
    return (wordCount / wordsPerMinute).ceil();
  }

  @override
  List<Object?> get props => [
        id,
        title,
        content,
        plainContent,
        createdAt,
        updatedAt,
        mood,
        tags,
        mediaAttachments,
        isFavorite,
        isEncrypted,
        backgroundColor,
        location,
        weather,
      ];
}
