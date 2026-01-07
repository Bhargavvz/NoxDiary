import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class MoodLegend extends StatelessWidget {
  const MoodLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLegendItem(
            context,
            '😄',
            'Excellent',
            AppColors.moodExcellent,
          ),
          _buildLegendItem(
            context,
            '🙂',
            'Good',
            AppColors.moodGood,
          ),
          _buildLegendItem(
            context,
            '😐',
            'Neutral',
            AppColors.moodNeutral,
          ),
          _buildLegendItem(
            context,
            '😔',
            'Bad',
            AppColors.moodBad,
          ),
          _buildLegendItem(
            context,
            '😢',
            'Terrible',
            AppColors.moodTerrible,
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(
    BuildContext context,
    String emoji,
    String label,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
