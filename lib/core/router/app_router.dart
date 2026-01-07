import 'package:flutter/material.dart';

import '../../features/splash/screens/splash_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/auth/screens/auth_screen.dart';
import '../../features/auth/screens/setup_pin_screen.dart';
import '../../features/auth/screens/setup_pattern_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/diary/screens/diary_editor_screen.dart';
import '../../features/diary/screens/diary_detail_screen.dart';
import '../../features/calendar/screens/calendar_screen.dart';
import '../../features/search/screens/search_screen.dart';
import '../../features/insights/screens/insights_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/settings/screens/security_settings_screen.dart';
import '../../features/settings/screens/theme_settings_screen.dart';
import '../../features/settings/screens/backup_settings_screen.dart';
import '../../features/settings/screens/reminder_settings_screen.dart';
import '../../features/export/screens/export_screen.dart';
import '../../features/achievements/screens/achievements_screen.dart';
import '../../features/voice/screens/voice_recording_screen.dart';
import '../../features/drawing/screens/drawing_screen.dart';
import '../../features/gratitude/screens/gratitude_screen.dart';
import '../../features/diary/screens/version_history_screen.dart';
import '../../features/diary/screens/focus_mode_screen.dart';
import '../../features/insights/screens/recap_screen.dart';

class AppRouter {
  AppRouter._();

  // Route names
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String auth = '/auth';
  static const String setupPin = '/setup-pin';
  static const String setupPattern = '/setup-pattern';
  static const String home = '/home';
  static const String diaryEditor = '/diary-editor';
  static const String diaryDetail = '/diary-detail';
  static const String calendar = '/calendar';
  static const String search = '/search';
  static const String insights = '/insights';
  static const String settings = '/settings';
  static const String securitySettings = '/settings/security';
  static const String themeSettings = '/settings/theme';
  static const String backupSettings = '/settings/backup';
  static const String reminderSettings = '/settings/reminders';
  static const String export = '/export';
  static const String achievements = '/achievements';
  static const String voiceRecording = '/voice-recording';
  static const String drawing = '/drawing';
  static const String gratitude = '/gratitude';
  static const String versionHistory = '/version-history';
  static const String focusMode = '/focus-mode';
  static const String recap = '/recap';

  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return _buildRoute(const SplashScreen(), routeSettings);
      
      case onboarding:
        return _buildRoute(const OnboardingScreen(), routeSettings);
      
      case auth:
        return _buildRoute(const AuthScreen(), routeSettings);
      
      case setupPin:
        return _buildRoute(const SetupPinScreen(), routeSettings);
      
      case setupPattern:
        final isChanging = routeSettings.arguments as bool? ?? false;
        return _buildRoute(
          SetupPatternScreen(isChangingPattern: isChanging),
          routeSettings,
        );
      
      case home:
        return _buildRoute(const HomeScreen(), routeSettings);
      
      case diaryEditor:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        return _buildRoute(
          DiaryEditorScreen(
            entryId: args?['entryId'],
            selectedDate: args?['selectedDate'],
          ),
          routeSettings,
        );
      
      case diaryDetail:
        final entryId = routeSettings.arguments as String;
        return _buildRoute(
          DiaryDetailScreen(entryId: entryId),
          routeSettings,
        );
      
      case calendar:
        return _buildRoute(const CalendarScreen(), routeSettings);
      
      case search:
        return _buildRoute(const SearchScreen(), routeSettings);
      
      case insights:
        return _buildRoute(const InsightsScreen(), routeSettings);
      
      case settings:
        return _buildRoute(const SettingsScreen(), routeSettings);
      
      case securitySettings:
        return _buildRoute(const SecuritySettingsScreen(), routeSettings);
      
      case themeSettings:
        return _buildRoute(const ThemeSettingsScreen(), routeSettings);
      
      case backupSettings:
        return _buildRoute(const BackupSettingsScreen(), routeSettings);
      
      case reminderSettings:
        return _buildRoute(const ReminderSettingsScreen(), routeSettings);
      
      case export:
        return _buildRoute(const ExportScreen(), routeSettings);
      
      case achievements:
        return _buildRoute(const AchievementsScreen(), routeSettings);
      
      case voiceRecording:
        return _buildRoute(const VoiceRecordingScreen(), routeSettings);
      
      case drawing:
        return _buildRoute(const DrawingScreen(), routeSettings);
      
      case gratitude:
        return _buildRoute(const GratitudeScreen(), routeSettings);
      
      case versionHistory:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return _buildRoute(
          VersionHistoryScreen(
            entryId: args['entryId'] as String,
            currentTitle: args['currentTitle'] as String? ?? 'Untitled',
          ),
          routeSettings,
        );
      
      case focusMode:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        return _buildRoute(
          FocusModeScreen(
            initialContent: args?['initialContent'],
            initialTitle: args?['initialTitle'],
          ),
          routeSettings,
        );
      
      case recap:
        final period = routeSettings.arguments as RecapPeriod? ?? RecapPeriod.weekly;
        return _buildRoute(
          RecapScreen(initialPeriod: period),
          routeSettings,
        );
      
      default:
        return _buildRoute(
          Scaffold(
            body: Center(
              child: Text('No route defined for ${routeSettings.name}'),
            ),
          ),
          routeSettings,
        );
    }
  }

  static PageRouteBuilder _buildRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  // Navigate with fade transition
  static PageRouteBuilder fadeRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
