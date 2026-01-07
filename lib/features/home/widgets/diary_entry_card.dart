import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../domain/entities/diary_entry.dart';

class DiaryEntryCard extends StatelessWidget {
  final DiaryEntry entry;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const DiaryEntryCard({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: entry.backgroundColor != null
          ? Color(entry.backgroundColor!).withOpacity(isDark ? 0.3 : 1.0)
          : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  // Mood emoji
                  if (entry.mood != null)
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.getMoodColor(entry.mood!.level)
                            .withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          entry.mood!.emoji,
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                    ),
                  if (entry.mood != null) const SizedBox(width: 12),
                  // Title & Time
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.title.isNotEmpty
                              ? entry.title
                              : 'Untitled Entry',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateTimeUtils.formatTime(entry.createdAt),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color
                                ?.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Favorite button
                  IconButton(
                    onPressed: onFavoriteToggle,
                    icon: Icon(
                      entry.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: entry.isFavorite
                          ? AppColors.error
                          : theme.iconTheme.color?.withOpacity(0.5),
                      size: 22,
                    ),
                  ),
                ],
              ),
              // Content preview
              if (entry.plainContent.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  entry.plainContent,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                    height: 1.5,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              // Tags
              if (entry.tags.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: entry.tags.take(3).map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tag.colorValue.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        tag.name,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: tag.colorValue,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              // Media indicators
              if (entry.mediaAttachments.isNotEmpty) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (entry.mediaAttachments.any((m) => m.isImage))
                      _buildMediaIndicator(
                        context,
                        Icons.image_outlined,
                        entry.mediaAttachments.where((m) => m.isImage).length,
                      ),
                    if (entry.mediaAttachments.any((m) => m.isAudio))
                      _buildMediaIndicator(
                        context,
                        Icons.mic_outlined,
                        entry.mediaAttachments.where((m) => m.isAudio).length,
                      ),
                    if (entry.mediaAttachments.any((m) => m.isVideo))
                      _buildMediaIndicator(
                        context,
                        Icons.videocam_outlined,
                        entry.mediaAttachments.where((m) => m.isVideo).length,
                      ),
                    if (entry.mediaAttachments.any((m) => m.isDrawing))
                      _buildMediaIndicator(
                        context,
                        Icons.brush_outlined,
                        entry.mediaAttachments.where((m) => m.isDrawing).length,
                      ),
                  ],
                ),
              ],
              // Word count & location
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.notes,
                    size: 14,
                    color: theme.iconTheme.color?.withOpacity(0.4),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${entry.wordCount} words',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.textTheme.bodySmall?.color?.withOpacity(0.5),
                    ),
                  ),
                  if (entry.location != null) ...[
                    const SizedBox(width: 12),
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: theme.iconTheme.color?.withOpacity(0.4),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        entry.location!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.textTheme.bodySmall?.color
                              ?.withOpacity(0.5),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaIndicator(BuildContext context, IconData icon, int count) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: theme.colorScheme.primary.withOpacity(0.7),
          ),
          const SizedBox(width: 4),
          Text(
            count.toString(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
