import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/diary_entry.dart';

class MoodChart extends StatelessWidget {
  final List<DiaryEntry> entries;
  final String period;

  const MoodChart({
    super.key,
    required this.entries,
    required this.period,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final spots = _getSpots();

    if (spots.isEmpty) {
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

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: isDark
                  ? AppColors.dividerDark
                  : AppColors.dividerLight,
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: _getInterval(),
              getTitlesWidget: (value, meta) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _getBottomTitle(value.toInt()),
                    style: TextStyle(
                      color: isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiaryLight,
                      fontSize: 10,
                    ),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: 1,
              getTitlesWidget: (value, meta) {
                if (value < 1 || value > 5) return const SizedBox.shrink();
                final emoji = _getMoodEmoji(value.toInt());
                return Text(
                  emoji,
                  style: const TextStyle(fontSize: 12),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: _getMaxX(),
        minY: 0.5,
        maxY: 5.5,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            gradient: const LinearGradient(
              colors: [
                AppColors.primary,
                AppColors.secondary,
              ],
            ),
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 4,
                  color: _getMoodColor(spot.y.round()),
                  strokeWidth: 2,
                  strokeColor: isDark ? AppColors.cardDark : AppColors.cardLight,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.primary.withOpacity(0.3),
                  AppColors.primary.withOpacity(0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<FlSpot> _getSpots() {
    final now = DateTime.now();
    final entriesWithMood = entries.where((e) => e.mood != null).toList();

    if (entriesWithMood.isEmpty) return [];

    // Group by day and calculate average mood
    final moodByDay = <int, List<int>>{};

    for (var entry in entriesWithMood) {
      int dayIndex;
      
      switch (period) {
        case 'Week':
          final diff = now.difference(entry.createdAt).inDays;
          if (diff > 6) continue;
          dayIndex = 6 - diff;
          break;
        case 'Month':
          final diff = now.difference(entry.createdAt).inDays;
          if (diff > 29) continue;
          dayIndex = (29 - diff) ~/ 5; // Group into 6 periods
          break;
        case 'Year':
          if (entry.createdAt.year != now.year) continue;
          dayIndex = entry.createdAt.month - 1;
          break;
        default:
          continue;
      }

      moodByDay.putIfAbsent(dayIndex, () => []);
      moodByDay[dayIndex]!.add(entry.mood!.level);
    }

    final spots = <FlSpot>[];
    for (var entry in moodByDay.entries) {
      final avgMood = entry.value.reduce((a, b) => a + b) / entry.value.length;
      spots.add(FlSpot(entry.key.toDouble(), avgMood));
    }

    spots.sort((a, b) => a.x.compareTo(b.x));
    return spots;
  }

  double _getMaxX() {
    switch (period) {
      case 'Week':
        return 6;
      case 'Month':
        return 5;
      case 'Year':
        return 11;
      default:
        return 6;
    }
  }

  double _getInterval() {
    switch (period) {
      case 'Week':
        return 1;
      case 'Month':
        return 1;
      case 'Year':
        return 1;
      default:
        return 1;
    }
  }

  String _getBottomTitle(int value) {
    final now = DateTime.now();

    switch (period) {
      case 'Week':
        final date = now.subtract(Duration(days: 6 - value));
        const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
        return days[date.weekday - 1];
      case 'Month':
        final weeksAgo = 5 - value;
        return '${weeksAgo}w';
      case 'Year':
        const months = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
        return months[value];
      default:
        return '';
    }
  }

  String _getMoodEmoji(int level) {
    switch (level) {
      case 5:
        return '😄';
      case 4:
        return '🙂';
      case 3:
        return '😐';
      case 2:
        return '😔';
      case 1:
        return '😢';
      default:
        return '';
    }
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
