import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/entities/diary_entry.dart';
import '../../../domain/entities/mood.dart';
import '../../diary/providers/diary_provider.dart';
import '../widgets/calendar_entry_list.dart';
import '../widgets/mood_legend.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<DiaryEntry>> _entriesByDate = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  List<DiaryEntry> _getEntriesForDay(DateTime day) {
    return _entriesByDate[_normalizeDate(day)] ?? [];
  }

  Color? _getMoodColorForDay(DateTime day) {
    final entries = _getEntriesForDay(day);
    if (entries.isEmpty) return null;

    // Calculate average mood for the day
    final moodsWithLevel = entries.where((e) => e.mood != null);
    if (moodsWithLevel.isEmpty) return null;

    final avgMood = moodsWithLevel
            .map((e) => e.mood!.level)
            .reduce((a, b) => a + b) /
        moodsWithLevel.length;

    return _getMoodColor(avgMood.round());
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

  @override
  Widget build(BuildContext context) {
    final entriesAsync = ref.watch(diaryNotifierProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Build entries map
    entriesAsync.whenData((entries) {
      _entriesByDate = {};
      for (var entry in entries) {
        final date = _normalizeDate(entry.createdAt);
        _entriesByDate.putIfAbsent(date, () => []);
        _entriesByDate[date]!.add(entry);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: () {
              setState(() {
                _focusedDay = DateTime.now();
                _selectedDay = DateTime.now();
              });
            },
            tooltip: 'Today',
          ),
        ],
      ),
      body: Column(
        children: [
          // Calendar Widget
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.cardLight,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TableCalendar<DiaryEntry>(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              calendarFormat: _calendarFormat,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              eventLoader: _getEntriesForDay,
              startingDayOfWeek: StartingDayOfWeek.monday,
              calendarStyle: CalendarStyle(
                outsideDaysVisible: false,
                weekendTextStyle: TextStyle(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
                todayDecoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                markerDecoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
                markersMaxCount: 1,
                markerSize: 8,
                markerMargin: const EdgeInsets.symmetric(horizontal: 1),
              ),
              headerStyle: HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
                formatButtonShowsNext: false,
                formatButtonDecoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                formatButtonTextStyle: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
                titleTextStyle: theme.textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, day, focusedDay) {
                  final moodColor = _getMoodColorForDay(day);
                  if (moodColor != null) {
                    return Container(
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: moodColor.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${day.day}',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight,
                          ),
                        ),
                      ),
                    );
                  }
                  return null;
                },
                markerBuilder: (context, day, events) {
                  if (events.isEmpty) return const SizedBox.shrink();
                  return Positioned(
                    bottom: 4,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  );
                },
              ),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },
              onPageChanged: (focusedDay) {
                _focusedDay = focusedDay;
              },
            ),
          ),
          const SizedBox(height: 16),
          // Mood Legend
          const MoodLegend(),
          const SizedBox(height: 16),
          // Entries for selected day
          Expanded(
            child: CalendarEntryList(
              entries: _selectedDay != null
                  ? _getEntriesForDay(_selectedDay!)
                  : [],
              selectedDate: _selectedDay ?? DateTime.now(),
              onEntryTap: (entry) {
                Navigator.pushNamed(
                  context,
                  AppRouter.diaryDetail,
                  arguments: entry.id,
                );
              },
              onAddEntry: () {
                Navigator.pushNamed(
                  context,
                  AppRouter.diaryEditor,
                  arguments: {'selectedDate': _selectedDay},
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
