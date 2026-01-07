import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:video_player/video_player.dart';

import '../../../domain/entities/media_attachment.dart';

enum MediaType { image, video, audio, drawing }

// Media state
class MediaState {
  final List<MediaAttachment> attachments;
  final bool isLoading;
  final bool isProcessing;
  final String? error;
  final double uploadProgress;

  const MediaState({
    this.attachments = const [],
    this.isLoading = false,
    this.isProcessing = false,
    this.error,
    this.uploadProgress = 0,
  });

  MediaState copyWith({
    List<MediaAttachment>? attachments,
    bool? isLoading,
    bool? isProcessing,
    String? error,
    double? uploadProgress,
  }) {
    return MediaState(
      attachments: attachments ?? this.attachments,
      isLoading: isLoading ?? this.isLoading,
      isProcessing: isProcessing ?? this.isProcessing,
      error: error,
      uploadProgress: uploadProgress ?? this.uploadProgress,
    );
  }
}

// Media notifier
class MediaNotifier extends StateNotifier<MediaState> {
  final ImagePicker _picker = ImagePicker();
  final Uuid _uuid = const Uuid();

  MediaNotifier() : super(const MediaState());

  /// Initialize with existing attachments
  void initializeAttachments(List<MediaAttachment> attachments) {
    state = state.copyWith(attachments: attachments);
  }

  /// Pick image from gallery
  Future<MediaAttachment?> pickImage() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image == null) {
        state = state.copyWith(isLoading: false);
        return null;
      }

      final attachment = await _processMediaFile(image, MediaType.image);
      _addAttachment(attachment);
      
      state = state.copyWith(isLoading: false);
      return attachment;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to pick image: $e',
      );
      return null;
    }
  }

  /// Take photo with camera
  Future<MediaAttachment?> takePhoto() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (photo == null) {
        state = state.copyWith(isLoading: false);
        return null;
      }

      final attachment = await _processMediaFile(photo, MediaType.image);
      _addAttachment(attachment);
      
      state = state.copyWith(isLoading: false);
      return attachment;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to take photo: $e',
      );
      return null;
    }
  }

  /// Pick video from gallery
  Future<MediaAttachment?> pickVideo() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final XFile? video = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 5),
      );

      if (video == null) {
        state = state.copyWith(isLoading: false);
        return null;
      }

      final attachment = await _processMediaFile(video, MediaType.video);
      _addAttachment(attachment);
      
      state = state.copyWith(isLoading: false);
      return attachment;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to pick video: $e',
      );
      return null;
    }
  }

  /// Record video with camera
  Future<MediaAttachment?> recordVideo() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final XFile? video = await _picker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(minutes: 2),
      );

      if (video == null) {
        state = state.copyWith(isLoading: false);
        return null;
      }

      final attachment = await _processMediaFile(video, MediaType.video);
      _addAttachment(attachment);
      
      state = state.copyWith(isLoading: false);
      return attachment;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to record video: $e',
      );
      return null;
    }
  }

  /// Pick multiple images
  Future<List<MediaAttachment>> pickMultipleImages({int limit = 10}) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
        limit: limit,
      );

      if (images.isEmpty) {
        state = state.copyWith(isLoading: false);
        return [];
      }

      final attachments = <MediaAttachment>[];
      for (var i = 0; i < images.length; i++) {
        state = state.copyWith(uploadProgress: i / images.length);
        final attachment = await _processMediaFile(images[i], MediaType.image);
        attachments.add(attachment);
        _addAttachment(attachment);
      }

      state = state.copyWith(isLoading: false, uploadProgress: 0);
      return attachments;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to pick images: $e',
      );
      return [];
    }
  }

  /// Add audio attachment
  Future<MediaAttachment?> addAudioAttachment(String audioPath) async {
    try {
      final file = File(audioPath);
      if (!await file.exists()) return null;

      final id = _uuid.v4();
      final directory = await getApplicationDocumentsDirectory();
      final mediaDir = Directory('${directory.path}/media');
      if (!await mediaDir.exists()) {
        await mediaDir.create(recursive: true);
      }

      final newPath = '${mediaDir.path}/$id.m4a';
      await file.copy(newPath);

      final stat = await File(newPath).stat();
      final attachment = MediaAttachment(
        id: id,
        type: MediaAttachmentType.audio,
        localPath: newPath,
        fileName: '$id.m4a',
        mimeType: 'audio/m4a',
        sizeBytes: stat.size,
        createdAt: DateTime.now(),
      );

      _addAttachment(attachment);
      return attachment;
    } catch (e) {
      debugPrint('Failed to add audio: $e');
      return null;
    }
  }

  /// Add drawing attachment
  Future<MediaAttachment?> addDrawingAttachment(Uint8List imageData) async {
    try {
      final id = _uuid.v4();
      final directory = await getApplicationDocumentsDirectory();
      final mediaDir = Directory('${directory.path}/media');
      if (!await mediaDir.exists()) {
        await mediaDir.create(recursive: true);
      }

      final path = '${mediaDir.path}/$id.png';
      await File(path).writeAsBytes(imageData);

      final attachment = MediaAttachment(
        id: id,
        type: MediaAttachmentType.image,
        localPath: path,
        fileName: '$id.png',
        mimeType: 'image/png',
        sizeBytes: imageData.length,
        createdAt: DateTime.now(),
        metadata: {'isDrawing': true},
      );

      _addAttachment(attachment);
      return attachment;
    } catch (e) {
      debugPrint('Failed to add drawing: $e');
      return null;
    }
  }

  /// Process and save media file
  Future<MediaAttachment> _processMediaFile(XFile file, MediaType type) async {
    final id = _uuid.v4();
    final directory = await getApplicationDocumentsDirectory();
    final mediaDir = Directory('${directory.path}/media');
    if (!await mediaDir.exists()) {
      await mediaDir.create(recursive: true);
    }

    final extension = file.path.split('.').last;
    final newPath = '${mediaDir.path}/$id.$extension';
    await File(file.path).copy(newPath);

    final stat = await File(newPath).stat();
    
    MediaAttachmentType attachmentType;
    String mimeType;
    Map<String, dynamic>? metadata;

    switch (type) {
      case MediaType.image:
        attachmentType = MediaAttachmentType.image;
        mimeType = 'image/$extension';
        // Get image dimensions would require additional processing
        break;
      case MediaType.video:
        attachmentType = MediaAttachmentType.video;
        mimeType = 'video/$extension';
        // Could add duration metadata here
        break;
      case MediaType.audio:
        attachmentType = MediaAttachmentType.audio;
        mimeType = 'audio/$extension';
        break;
      case MediaType.drawing:
        attachmentType = MediaAttachmentType.image;
        mimeType = 'image/png';
        metadata = {'isDrawing': true};
        break;
    }

    return MediaAttachment(
      id: id,
      type: attachmentType,
      localPath: newPath,
      fileName: file.name,
      mimeType: mimeType,
      sizeBytes: stat.size,
      createdAt: DateTime.now(),
      metadata: metadata,
    );
  }

  void _addAttachment(MediaAttachment attachment) {
    state = state.copyWith(
      attachments: [...state.attachments, attachment],
    );
  }

  /// Remove attachment
  Future<void> removeAttachment(String id) async {
    final attachment = state.attachments.firstWhere(
      (a) => a.id == id,
      orElse: () => throw Exception('Attachment not found'),
    );

    // Delete file
    if (attachment.localPath != null) {
      final file = File(attachment.localPath!);
      if (await file.exists()) {
        await file.delete();
      }
    }

    state = state.copyWith(
      attachments: state.attachments.where((a) => a.id != id).toList(),
    );
  }

  /// Clear all attachments
  Future<void> clearAttachments() async {
    for (final attachment in state.attachments) {
      if (attachment.localPath != null) {
        final file = File(attachment.localPath!);
        if (await file.exists()) {
          await file.delete();
        }
      }
    }
    state = state.copyWith(attachments: []);
  }

  /// Get attachment by ID
  MediaAttachment? getAttachment(String id) {
    try {
      return state.attachments.firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get total size of attachments
  int get totalSizeBytes {
    return state.attachments.fold(0, (sum, a) => sum + a.sizeBytes);
  }

  /// Get formatted total size
  String get formattedTotalSize {
    final bytes = totalSizeBytes;
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void reset() {
    state = const MediaState();
  }
}

// Providers
final mediaProvider = StateNotifierProvider<MediaNotifier, MediaState>((ref) {
  return MediaNotifier();
});

// Derived providers
final mediaAttachmentsProvider = Provider<List<MediaAttachment>>((ref) {
  return ref.watch(mediaProvider).attachments;
});

final mediaLoadingProvider = Provider<bool>((ref) {
  return ref.watch(mediaProvider).isLoading;
});

final mediaErrorProvider = Provider<String?>((ref) {
  return ref.watch(mediaProvider).error;
});

final mediaCountProvider = Provider<int>((ref) {
  return ref.watch(mediaProvider).attachments.length;
});

final imageAttachmentsProvider = Provider<List<MediaAttachment>>((ref) {
  return ref.watch(mediaProvider).attachments
      .where((a) => a.type == MediaAttachmentType.image)
      .toList();
});

final videoAttachmentsProvider = Provider<List<MediaAttachment>>((ref) {
  return ref.watch(mediaProvider).attachments
      .where((a) => a.type == MediaAttachmentType.video)
      .toList();
});

final audioAttachmentsProvider = Provider<List<MediaAttachment>>((ref) {
  return ref.watch(mediaProvider).attachments
      .where((a) => a.type == MediaAttachmentType.audio)
      .toList();
});
