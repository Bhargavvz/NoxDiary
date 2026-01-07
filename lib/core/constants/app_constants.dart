class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'NOXDIARY';
  static const String appTagline = 'Your Private Mind. Encrypted. Intelligent. Timeless.';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String keyFirstLaunch = 'first_launch';
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyPinSetup = 'pin_setup';
  static const String keyEncryptionKey = 'encryption_key';
  static const String keyUserPin = 'user_pin';
  static const String keyBiometricEnabled = 'biometric_enabled';
  static const String keyStealthMode = 'stealth_mode';
  static const String keyDecoyPin = 'decoy_pin';
  static const String keyAuthMethod = 'auth_method'; // 'pin' or 'pattern'
  static const String keyUserPattern = 'user_pattern';
  static const String keyDecoyPattern = 'decoy_pattern';
  static const String keyAutoLockTimeout = 'auto_lock_timeout'; // in minutes
  static const String keyLastActiveTime = 'last_active_time';
  static const String keyThemeMode = 'theme_mode';
  static const String keyAmoledDark = 'amoled_dark';
  static const String keyFontFamily = 'font_family';
  static const String keyReminderEnabled = 'reminder_enabled';
  static const String keyReminderTime = 'reminder_time';
  static const String keyCurrentStreak = 'current_streak';
  static const String keyLongestStreak = 'longest_streak';
  static const String keyLastEntryDate = 'last_entry_date';
  static const String keyTotalEntries = 'total_entries';

  // Hive Box Names
  static const String boxSettings = 'settings';
  static const String boxDiaryEntries = 'diary_entries';
  static const String boxTags = 'tags';
  static const String boxStreaks = 'streaks';
  static const String boxAchievements = 'achievements';
  static const String boxVoiceRecordings = 'voice_recordings';
  static const String boxDrawings = 'drawings';

  // Mood Levels
  static const int moodExcellent = 5;
  static const int moodGood = 4;
  static const int moodNeutral = 3;
  static const int moodBad = 2;
  static const int moodTerrible = 1;

  // Mood Emojis
  static const Map<int, String> moodEmojis = {
    5: '😄',
    4: '🙂',
    3: '😐',
    2: '😔',
    1: '😢',
  };

  // Mood Labels
  static const Map<int, String> moodLabels = {
    5: 'Excellent',
    4: 'Good',
    3: 'Neutral',
    2: 'Bad',
    1: 'Terrible',
  };

  // Default Tags
  static const List<String> defaultTags = [
    'Personal',
    'Work',
    'Health',
    'Travel',
    'Family',
    'Friends',
    'Goals',
    'Gratitude',
    'Dreams',
    'Ideas',
  ];

  // Animations Duration
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);

  // Pagination
  static const int pageSize = 20;

  // Max Lengths
  static const int maxTitleLength = 200;
  static const int maxTagLength = 50;
  static const int maxTagsPerEntry = 10;

  // File Sizes (in bytes)
  static const int maxImageSize = 10 * 1024 * 1024; // 10 MB
  static const int maxVideoSize = 50 * 1024 * 1024; // 50 MB
  static const int maxAudioSize = 20 * 1024 * 1024; // 20 MB

  // Export Formats
  static const String exportPdf = 'pdf';
  static const String exportTxt = 'txt';
  static const String exportMarkdown = 'md';
  static const String exportJson = 'json';

  // AI Settings
  static const int maxTokensForSummary = 500;
  static const int maxTokensForEnhancement = 1000;

  // Achievement Thresholds
  static const int streakBronze = 7;
  static const int streakSilver = 30;
  static const int streakGold = 100;
  static const int streakDiamond = 365;

  static const int entriesBronze = 10;
  static const int entriesSilver = 50;
  static const int entriesGold = 200;
  static const int entriesDiamond = 500;
}
