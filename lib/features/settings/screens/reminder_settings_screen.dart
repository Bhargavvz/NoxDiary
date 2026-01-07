import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/services/notification_service.dart';
import '../providers/settings_provider.dart';

class ReminderSettingsScreen extends ConsumerStatefulWidget {
  const ReminderSettingsScreen({super.key});

  @override
  ConsumerState<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends ConsumerState<ReminderSettingsScreen> {
  bool _dailyReminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 21, minute: 0);
  bool _smartRemindersEnabled = false;
  bool _streakRemindersEnabled = true;
  bool _weeklyRecapEnabled = true;
  int _selectedDayOfWeek = 7; // Sunday
  String _selectedReminderTone = 'Gentle';
  List<int> _selectedDays = [1, 2, 3, 4, 5, 6, 7]; // All days

  final List<String> _reminderMessages = [
    "Time to reflect on your day ✨",
    "Your diary is waiting for you 📝",
    "A moment of reflection awaits 🌙",
    "Capture today's memories 💭",
    "How was your day? Let's write! 🌟",
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    final settings = ref.read(settingsNotifierProvider);
    setState(() {
      _dailyReminderEnabled = settings.reminderEnabled;
      if (settings.reminderTime != null) {
        _reminderTime = settings.reminderTime!;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // Reminder Preview Card
          _buildReminderPreview(context),
          const SizedBox(height: 24),

          // Daily Reminder Section
          _buildSectionHeader(context, 'Daily Reminder'),
          _buildDailyReminderTile(context),
          const SizedBox(height: 16),

          if (_dailyReminderEnabled) ...[
            // Time Selection
            _buildTimeSelector(context),
            const SizedBox(height: 16),

            // Days Selection
            _buildDaysSelector(context),
            const SizedBox(height: 24),

            // Reminder Tone
            _buildSectionHeader(context, 'Notification Style'),
            _buildReminderToneSelector(context),
            const SizedBox(height: 24),
          ],

          // Smart Reminders Section
          _buildSectionHeader(context, 'Smart Reminders'),
          _buildSmartRemindersTile(context),
          _buildStreakRemindersTile(context),
          const SizedBox(height: 24),

          // Weekly Recap Section
          _buildSectionHeader(context, 'Weekly Recap'),
          _buildWeeklyRecapTile(context),
          const SizedBox(height: 24),

          // Custom Messages Section
          _buildSectionHeader(context, 'Reminder Messages'),
          _buildCustomMessages(context),
          const SizedBox(height: 32),

          // Test Notification
          _buildTestNotificationButton(context),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildReminderPreview(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Notification Preview
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? Colors.black12 : Colors.grey[100],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.auto_stories, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'NOXDIARY',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _formatTime(_reminderTime),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark
                                  ? AppColors.textSecondaryDark
                                  : AppColors.textSecondaryLight,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _reminderMessages[0],
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Status
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _dailyReminderEnabled
                      ? Icons.notifications_active
                      : Icons.notifications_off_outlined,
                  color: _dailyReminderEnabled ? AppColors.success : AppColors.textSecondaryLight,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  _dailyReminderEnabled
                      ? 'Next reminder: ${_getNextReminderText()}'
                      : 'Reminders are disabled',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: _dailyReminderEnabled
                        ? AppColors.success
                        : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getNextReminderText() {
    final now = TimeOfDay.now();
    final isToday = _reminderTime.hour > now.hour ||
        (_reminderTime.hour == now.hour && _reminderTime.minute > now.minute);
    return '${isToday ? "Today" : "Tomorrow"} at ${_formatTime(_reminderTime)}';
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildDailyReminderTile(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.alarm, color: AppColors.primary, size: 22),
        ),
        title: const Text('Daily Writing Reminder'),
        subtitle: Text(_dailyReminderEnabled ? 'At ${_formatTime(_reminderTime)}' : 'Disabled'),
        trailing: Switch.adaptive(
          value: _dailyReminderEnabled,
          onChanged: (value) async {
            setState(() {
              _dailyReminderEnabled = value;
            });
            await ref.read(settingsNotifierProvider.notifier).setReminderEnabled(value);
            if (value) {
              await ref.read(settingsNotifierProvider.notifier).setReminderTime(_reminderTime);
            }
          },
          activeColor: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildTimeSelector(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.secondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.access_time, color: AppColors.secondary, size: 22),
        ),
        title: const Text('Reminder Time'),
        trailing: TextButton(
          onPressed: () => _selectTime(context),
          child: Text(
            _formatTime(_reminderTime),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDaysSelector(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Repeat on',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final dayNumber = index + 1;
              final isSelected = _selectedDays.contains(dayNumber);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedDays.remove(dayNumber);
                    } else {
                      _selectedDays.add(dayNumber);
                    }
                    _selectedDays.sort();
                  });
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : (isDark ? AppColors.dividerDark : AppColors.dividerLight),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      days[index],
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderToneSelector(BuildContext context) {
    final tones = ['Gentle', 'Cheerful', 'Motivating', 'Silent'];
    final icons = [Icons.spa, Icons.celebration, Icons.rocket_launch, Icons.volume_off];
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 80,
      margin: const EdgeInsets.only(left: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tones.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedReminderTone == tones[index];
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedReminderTone = tones[index];
              });
            },
            child: Container(
              width: 90,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(0.1)
                    : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark ? AppColors.dividerDark : AppColors.dividerLight),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icons[index],
                    color: isSelected ? AppColors.primary : null,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tones[index],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : null,
                      color: isSelected ? AppColors.primary : null,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSmartRemindersTile(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.info.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.psychology, color: AppColors.info, size: 22),
        ),
        title: const Text('Smart Reminders'),
        subtitle: const Text('Remind when you miss writing'),
        trailing: Switch.adaptive(
          value: _smartRemindersEnabled,
          onChanged: (value) {
            setState(() {
              _smartRemindersEnabled = value;
            });
          },
          activeColor: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildStreakRemindersTile(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.warning.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.local_fire_department, color: AppColors.warning, size: 22),
        ),
        title: const Text('Streak Protection'),
        subtitle: const Text('Alert before losing your streak'),
        trailing: Switch.adaptive(
          value: _streakRemindersEnabled,
          onChanged: (value) {
            setState(() {
              _streakRemindersEnabled = value;
            });
          },
          activeColor: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildWeeklyRecapTile(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.summarize, color: AppColors.success, size: 22),
            ),
            title: const Text('Weekly Recap'),
            subtitle: const Text('Get a summary of your week'),
            trailing: Switch.adaptive(
              value: _weeklyRecapEnabled,
              onChanged: (value) {
                setState(() {
                  _weeklyRecapEnabled = value;
                });
              },
              activeColor: AppColors.primary,
            ),
          ),
          if (_weeklyRecapEnabled) ...[
            const Divider(height: 1),
            ListTile(
              leading: const SizedBox(width: 40),
              title: const Text('Send on'),
              trailing: DropdownButton<int>(
                value: _selectedDayOfWeek,
                underline: const SizedBox(),
                items: List.generate(7, (index) {
                  return DropdownMenuItem(
                    value: index + 1,
                    child: Text(days[index]),
                  );
                }),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedDayOfWeek = value;
                    });
                  }
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCustomMessages(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Message Rotation',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              TextButton.icon(
                onPressed: _addCustomMessage,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(_reminderMessages.length, (index) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Colors.black12 : Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _reminderMessages[index],
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  if (index >= 5)
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () {
                        setState(() {
                          _reminderMessages.removeAt(index);
                        });
                      },
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTestNotificationButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: OutlinedButton.icon(
        onPressed: _sendTestNotification,
        icon: const Icon(Icons.notifications_outlined),
        label: const Text('Send Test Notification'),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          side: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _reminderTime) {
      setState(() {
        _reminderTime = picked;
      });
      await ref.read(settingsNotifierProvider.notifier).setReminderTime(picked);
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  void _addCustomMessage() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Custom Message'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter your reminder message',
          ),
          maxLength: 100,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() {
                  _reminderMessages.add(controller.text);
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _sendTestNotification() async {
    // Send test notification
    await NotificationService.instance.showNotification(
      title: 'NOXDIARY',
      body: _reminderMessages[DateTime.now().second % _reminderMessages.length],
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Test notification sent!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}
