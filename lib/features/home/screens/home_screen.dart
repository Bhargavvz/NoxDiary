import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../diary/providers/diary_provider.dart';
import '../../calendar/screens/calendar_screen.dart';
import '../../insights/screens/insights_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/diary_entry_card.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/bottom_nav_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  // Map bottom nav indices to page indices (skipping index 2 for FAB)
  int _getPageIndex(int navIndex) {
    // Nav indices: 0=Home, 1=Calendar, 3=Insights, 4=Settings
    // Page indices: 0=Home, 1=Calendar, 2=Insights, 3=Settings
    switch (navIndex) {
      case 0:
        return 0;
      case 1:
        return 1;
      case 3:
        return 2;
      case 4:
        return 3;
      default:
        return 0;
    }
  }

  int _getNavIndex(int pageIndex) {
    switch (pageIndex) {
      case 0:
        return 0;
      case 1:
        return 1;
      case 2:
        return 3;
      case 3:
        return 4;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pageIndex = _getPageIndex(_currentIndex);

    return Scaffold(
      body: IndexedStack(
        index: pageIndex,
        children: [
          // Page 0: Home/Diary entries
          _buildDiaryPage(),
          // Page 1: Calendar
          const CalendarScreen(),
          // Page 2: Insights/Analytics
          const InsightsScreen(),
          // Page 3: Settings
          const SettingsScreen(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, AppRouter.diaryEditor);
        },
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildDiaryPage() {
    final entriesAsync = ref.watch(diaryNotifierProvider);

    return SafeArea(
      child: Column(
        children: [
          // App Bar
          const HomeAppBar(),
          // Content
          Expanded(
            child: entriesAsync.when(
              data: (entries) {
                if (entries.isEmpty) {
                  return const EmptyStateWidget();
                }
                return _buildEntriesList(entries);
              },
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Something went wrong',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        ref.refresh(diaryNotifierProvider);
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntriesList(List<dynamic> entries) {
    // Group entries by date
    final groupedEntries = <String, List<dynamic>>{};
    
    for (var entry in entries) {
      String dateKey;
      if (DateTimeUtils.isToday(entry.createdAt)) {
        dateKey = 'Today';
      } else if (DateTimeUtils.isYesterday(entry.createdAt)) {
        dateKey = 'Yesterday';
      } else if (DateTimeUtils.isThisWeek(entry.createdAt)) {
        dateKey = DateTimeUtils.formatDay(entry.createdAt);
      } else {
        dateKey = DateTimeUtils.formatDate(entry.createdAt);
      }
      
      groupedEntries.putIfAbsent(dateKey, () => []);
      groupedEntries[dateKey]!.add(entry);
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: groupedEntries.length,
      itemBuilder: (context, index) {
        final dateKey = groupedEntries.keys.elementAt(index);
        final dateEntries = groupedEntries[dateKey]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                dateKey,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            ...dateEntries.map(
              (entry) => DiaryEntryCard(
                entry: entry,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRouter.diaryDetail,
                    arguments: entry.id,
                  );
                },
                onFavoriteToggle: () {
                  ref.read(diaryNotifierProvider.notifier).toggleFavorite(entry.id);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

