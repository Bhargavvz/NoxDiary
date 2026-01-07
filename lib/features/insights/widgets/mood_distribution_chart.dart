import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/mood.dart';

class MoodDistributionChart extends StatelessWidget {
  final Map<int, int> moodCounts;

  const MoodDistributionChart({
    super.key,
    required this.moodCounts,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = moodCounts.values.isEmpty 
        ? 1 
        : moodCounts.values.reduce((a, b) => a + b);

    if (moodCounts.isEmpty || total == 0) {
      return Center(
        child: Text(
          'No mood data available',
          style: TextStyle(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: _getSections(total),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: Mood.allMoods.map((mood) {
              final count = moodCounts[mood.level] ?? 0;
              final percentage = (count / total * 100).toStringAsFixed(0);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _getMoodColor(mood.level),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      mood.emoji,
                      style: const TextStyle(fontSize: 14),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$percentage%',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  List<PieChartSectionData> _getSections(int total) {
    return Mood.allMoods.map((mood) {
      final count = moodCounts[mood.level] ?? 0;
      final percentage = count / total * 100;
      
      if (count == 0) {
        return PieChartSectionData(
          color: Colors.transparent,
          value: 0,
          showTitle: false,
          radius: 0,
        );
      }

      return PieChartSectionData(
        color: _getMoodColor(mood.level),
        value: percentage,
        title: '',
        radius: 30,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();
  }

  Color _getMoodColor(int level) {
    switch (level) {
      case 5:
        return AppColors.moodExcellent;
      case 4:
        return AppColors.moodGood;
      case 3:
        return AppColors.moodNeutral;
      case 2:
        return AppColors.moodBad;
      case 1:
        return AppColors.moodTerrible;
      default:
        return AppColors.moodNeutral;
    }
  }
}
