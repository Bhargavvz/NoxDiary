import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/media_attachment.dart';
import '../providers/media_provider.dart';

/// Media Picker Widget for selecting and displaying media attachments
class MediaPickerWidget extends ConsumerWidget {
  final Function(List<MediaAttachment>)? onMediaChanged;
  final int maxAttachments;

  const MediaPickerWidget({
    super.key,
    this.onMediaChanged,
    this.maxAttachments = 10,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaState = ref.watch(mediaProvider);
    final mediaNotifier = ref.read(mediaProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Attachment preview grid
        if (mediaState.attachments.isNotEmpty)
          _buildAttachmentGrid(context, ref, mediaState.attachments),

        // Add media button
        if (mediaState.attachments.length < maxAttachments)
          _buildAddMediaButton(context, ref),

        // Loading indicator
        if (mediaState.isLoading)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          ),

        // Error message
        if (mediaState.error != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              mediaState.error!,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildAttachmentGrid(
    BuildContext context,
    WidgetRef ref,
    List<MediaAttachment> attachments,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: attachments.map((attachment) {
          return _buildAttachmentThumbnail(context, ref, attachment);
        }).toList(),
      ),
    );
  }

  Widget _buildAttachmentThumbnail(
    BuildContext context,
    WidgetRef ref,
    MediaAttachment attachment,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        GestureDetector(
          onTap: () => _showAttachmentPreview(context, attachment),
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: _buildThumbnailContent(attachment),
            ),
          ),
        ),
        // Remove button
        Positioned(
          top: -4,
          right: -4,
          child: GestureDetector(
            onTap: () {
              ref.read(mediaProvider.notifier).removeAttachment(attachment.id);
              onMediaChanged?.call(ref.read(mediaProvider).attachments);
            },
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close,
                size: 14,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildThumbnailContent(MediaAttachment attachment) {
    switch (attachment.type) {
      case MediaAttachmentType.image:
        if (attachment.localPath != null) {
          return Image.file(
            File(attachment.localPath!),
            fit: BoxFit.cover,
            width: 80,
            height: 80,
          );
        }
        return const _MediaPlaceholder(icon: Icons.image);
      
      case MediaAttachmentType.video:
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              color: Colors.black87,
              width: 80,
              height: 80,
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 24,
              ),
            ),
          ],
        );
      
      case MediaAttachmentType.audio:
        return Container(
          color: AppColors.primary.withOpacity(0.1),
          child: const Center(
            child: Icon(
              Icons.audiotrack,
              color: AppColors.primary,
              size: 32,
            ),
          ),
        );
      
      default:
        return const _MediaPlaceholder(icon: Icons.attach_file);
    }
  }

  Widget _buildAddMediaButton(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => _showMediaOptionsSheet(context, ref),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              color: AppColors.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Add Media',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMediaOptionsSheet(BuildContext context, WidgetRef ref) {
    final mediaNotifier = ref.read(mediaProvider.notifier);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Add Media',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              
              _MediaOptionTile(
                icon: Icons.photo_library,
                title: 'Choose from Gallery',
                subtitle: 'Select photos from your device',
                color: AppColors.primary,
                onTap: () async {
                  Navigator.pop(context);
                  await mediaNotifier.pickImage();
                  onMediaChanged?.call(ref.read(mediaProvider).attachments);
                },
              ),
              
              _MediaOptionTile(
                icon: Icons.camera_alt,
                title: 'Take Photo',
                subtitle: 'Use camera to capture a moment',
                color: AppColors.secondary,
                onTap: () async {
                  Navigator.pop(context);
                  await mediaNotifier.takePhoto();
                  onMediaChanged?.call(ref.read(mediaProvider).attachments);
                },
              ),
              
              _MediaOptionTile(
                icon: Icons.video_library,
                title: 'Choose Video',
                subtitle: 'Select a video from gallery',
                color: AppColors.moodGood,
                onTap: () async {
                  Navigator.pop(context);
                  await mediaNotifier.pickVideo();
                  onMediaChanged?.call(ref.read(mediaProvider).attachments);
                },
              ),
              
              _MediaOptionTile(
                icon: Icons.videocam,
                title: 'Record Video',
                subtitle: 'Record a new video',
                color: AppColors.moodAwesome,
                onTap: () async {
                  Navigator.pop(context);
                  await mediaNotifier.recordVideo();
                  onMediaChanged?.call(ref.read(mediaProvider).attachments);
                },
              ),
              
              _MediaOptionTile(
                icon: Icons.photo_library_outlined,
                title: 'Multiple Photos',
                subtitle: 'Select multiple images at once',
                color: AppColors.info,
                onTap: () async {
                  Navigator.pop(context);
                  await mediaNotifier.pickMultipleImages();
                  onMediaChanged?.call(ref.read(mediaProvider).attachments);
                },
              ),
              
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showAttachmentPreview(BuildContext context, MediaAttachment attachment) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (attachment.type == MediaAttachmentType.image &&
                attachment.localPath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(attachment.localPath!),
                  fit: BoxFit.contain,
                ),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaPlaceholder extends StatelessWidget {
  final IconData icon;

  const _MediaPlaceholder({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary.withOpacity(0.1),
      child: Center(
        child: Icon(
          icon,
          color: AppColors.primary.withOpacity(0.5),
          size: 32,
        ),
      ),
    );
  }
}

class _MediaOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MediaOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
        ),
      ),
      onTap: onTap,
    );
  }
}

/// Compact media button for toolbar
class MediaToolbarButton extends ConsumerWidget {
  final VoidCallback? onTap;

  const MediaToolbarButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attachmentCount = ref.watch(mediaCountProvider);

    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.attach_file),
          onPressed: onTap,
          tooltip: 'Add media',
        ),
        if (attachmentCount > 0)
          Positioned(
            top: 4,
            right: 4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$attachmentCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
