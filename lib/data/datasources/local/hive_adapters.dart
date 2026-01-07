import 'package:hive_flutter/hive_flutter.dart';

import '../../../domain/entities/diary_entry.dart';
import '../../../domain/entities/tag.dart';
import '../../../domain/entities/mood.dart';
import '../../../domain/entities/media_attachment.dart';

void registerHiveAdapters() {
  // Register adapters
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(DiaryEntryAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(TagAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(MoodAdapter());
  }
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(MediaAttachmentAdapter());
  }
  if (!Hive.isAdapterRegistered(4)) {
    Hive.registerAdapter(MediaTypeAdapter());
  }
}

// DiaryEntry Adapter
class DiaryEntryAdapter extends TypeAdapter<DiaryEntry> {
  @override
  final int typeId = 0;

  @override
  DiaryEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DiaryEntry(
      id: fields[0] as String,
      title: fields[1] as String,
      content: fields[2] as String,
      plainContent: fields[3] as String,
      createdAt: fields[4] as DateTime,
      updatedAt: fields[5] as DateTime,
      mood: fields[6] as Mood?,
      tags: (fields[7] as List).cast<Tag>(),
      mediaAttachments: (fields[8] as List).cast<MediaAttachment>(),
      isFavorite: fields[9] as bool,
      isEncrypted: fields[10] as bool,
      backgroundColor: fields[11] as int?,
      location: fields[12] as String?,
      weather: fields[13] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, DiaryEntry obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.plainContent)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.updatedAt)
      ..writeByte(6)
      ..write(obj.mood)
      ..writeByte(7)
      ..write(obj.tags)
      ..writeByte(8)
      ..write(obj.mediaAttachments)
      ..writeByte(9)
      ..write(obj.isFavorite)
      ..writeByte(10)
      ..write(obj.isEncrypted)
      ..writeByte(11)
      ..write(obj.backgroundColor)
      ..writeByte(12)
      ..write(obj.location)
      ..writeByte(13)
      ..write(obj.weather);
  }
}

// Tag Adapter
class TagAdapter extends TypeAdapter<Tag> {
  @override
  final int typeId = 1;

  @override
  Tag read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Tag(
      id: fields[0] as String,
      name: fields[1] as String,
      color: fields[2] as int,
      createdAt: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Tag obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.color)
      ..writeByte(3)
      ..write(obj.createdAt);
  }
}

// Mood Adapter
class MoodAdapter extends TypeAdapter<Mood> {
  @override
  final int typeId = 2;

  @override
  Mood read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Mood(
      level: fields[0] as int,
      emoji: fields[1] as String,
      label: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Mood obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.level)
      ..writeByte(1)
      ..write(obj.emoji)
      ..writeByte(2)
      ..write(obj.label);
  }
}

// MediaAttachment Adapter
class MediaAttachmentAdapter extends TypeAdapter<MediaAttachment> {
  @override
  final int typeId = 3;

  @override
  MediaAttachment read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MediaAttachment(
      id: fields[0] as String,
      path: fields[1] as String,
      type: fields[2] as MediaType,
      createdAt: fields[3] as DateTime,
      thumbnailPath: fields[4] as String?,
      duration: fields[5] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, MediaAttachment obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.path)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.thumbnailPath)
      ..writeByte(5)
      ..write(obj.duration);
  }
}

// MediaType Adapter
class MediaTypeAdapter extends TypeAdapter<MediaType> {
  @override
  final int typeId = 4;

  @override
  MediaType read(BinaryReader reader) {
    return MediaType.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, MediaType obj) {
    writer.writeByte(obj.index);
  }
}
