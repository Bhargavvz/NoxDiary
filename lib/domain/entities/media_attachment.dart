import 'package:equatable/equatable.dart';

enum MediaType {
  image,
  video,
  audio,
  drawing,
}

class MediaAttachment extends Equatable {
  final String id;
  final String path;
  final MediaType type;
  final DateTime createdAt;
  final String? thumbnailPath;
  final int? duration; // in seconds, for audio/video

  const MediaAttachment({
    required this.id,
    required this.path,
    required this.type,
    required this.createdAt,
    this.thumbnailPath,
    this.duration,
  });

  MediaAttachment copyWith({
    String? id,
    String? path,
    MediaType? type,
    DateTime? createdAt,
    String? thumbnailPath,
    int? duration,
  }) {
    return MediaAttachment(
      id: id ?? this.id,
      path: path ?? this.path,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      duration: duration ?? this.duration,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'path': path,
      'type': type.name,
      'createdAt': createdAt.toIso8601String(),
      'thumbnailPath': thumbnailPath,
      'duration': duration,
    };
  }

  factory MediaAttachment.fromJson(Map<String, dynamic> json) {
    return MediaAttachment(
      id: json['id'] as String,
      path: json['path'] as String,
      type: MediaType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => MediaType.image,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      thumbnailPath: json['thumbnailPath'] as String?,
      duration: json['duration'] as int?,
    );
  }

  String get formattedDuration {
    if (duration == null) return '';
    final minutes = duration! ~/ 60;
    final seconds = duration! % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  bool get isImage => type == MediaType.image;
  bool get isVideo => type == MediaType.video;
  bool get isAudio => type == MediaType.audio;
  bool get isDrawing => type == MediaType.drawing;

  @override
  List<Object?> get props => [id, path, type, createdAt, thumbnailPath, duration];
}
