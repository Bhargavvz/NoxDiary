import 'package:equatable/equatable.dart';

/// Represents a version/snapshot of a diary entry
class EntryVersion extends Equatable {
  final String id;
  final String entryId;
  final String title;
  final String content; // Rich text / Markdown content
  final String plainContent; // Plain text for comparison
  final DateTime savedAt;
  final int versionNumber;
  final String? changeDescription; // Optional description of what changed

  const EntryVersion({
    required this.id,
    required this.entryId,
    required this.title,
    required this.content,
    required this.plainContent,
    required this.savedAt,
    required this.versionNumber,
    this.changeDescription,
  });

  EntryVersion copyWith({
    String? id,
    String? entryId,
    String? title,
    String? content,
    String? plainContent,
    DateTime? savedAt,
    int? versionNumber,
    String? changeDescription,
  }) {
    return EntryVersion(
      id: id ?? this.id,
      entryId: entryId ?? this.entryId,
      title: title ?? this.title,
      content: content ?? this.content,
      plainContent: plainContent ?? this.plainContent,
      savedAt: savedAt ?? this.savedAt,
      versionNumber: versionNumber ?? this.versionNumber,
      changeDescription: changeDescription ?? this.changeDescription,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'entryId': entryId,
      'title': title,
      'content': content,
      'plainContent': plainContent,
      'savedAt': savedAt.toIso8601String(),
      'versionNumber': versionNumber,
      'changeDescription': changeDescription,
    };
  }

  factory EntryVersion.fromJson(Map<String, dynamic> json) {
    return EntryVersion(
      id: json['id'] as String,
      entryId: json['entryId'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      plainContent: json['plainContent'] as String,
      savedAt: DateTime.parse(json['savedAt'] as String),
      versionNumber: json['versionNumber'] as int,
      changeDescription: json['changeDescription'] as String?,
    );
  }

  /// Get word count
  int get wordCount {
    if (plainContent.isEmpty) return 0;
    return plainContent.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).length;
  }

  /// Get character count
  int get characterCount => plainContent.length;

  @override
  List<Object?> get props => [
        id,
        entryId,
        title,
        content,
        plainContent,
        savedAt,
        versionNumber,
        changeDescription,
      ];
}

/// Represents the difference between two versions
class VersionDiff {
  final EntryVersion oldVersion;
  final EntryVersion newVersion;
  final int addedWords;
  final int removedWords;
  final int addedChars;
  final int removedChars;

  const VersionDiff({
    required this.oldVersion,
    required this.newVersion,
    required this.addedWords,
    required this.removedWords,
    required this.addedChars,
    required this.removedChars,
  });

  factory VersionDiff.calculate(EntryVersion old, EntryVersion newV) {
    final oldWords = old.plainContent.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toSet();
    final newWords = newV.plainContent.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toSet();

    final addedWords = newWords.difference(oldWords).length;
    final removedWords = oldWords.difference(newWords).length;

    return VersionDiff(
      oldVersion: old,
      newVersion: newV,
      addedWords: addedWords,
      removedWords: removedWords,
      addedChars: newV.characterCount - old.characterCount,
      removedChars: old.characterCount - newV.characterCount,
    );
  }

  bool get hasChanges => addedWords > 0 || removedWords > 0;

  String get summary {
    final parts = <String>[];
    if (addedWords > 0) parts.add('+$addedWords words');
    if (removedWords > 0) parts.add('-$removedWords words');
    if (parts.isEmpty) return 'No changes';
    return parts.join(', ');
  }
}
