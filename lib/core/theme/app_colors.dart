import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryDark = Color(0xFF818CF8);
  static const Color secondary = Color(0xFF8B5CF6);
  static const Color secondaryDark = Color(0xFFA78BFA);

  // Background Colors - Light
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color inputFillLight = Color(0xFFF1F5F9);

  // Background Colors - Dark
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color cardDark = Color(0xFF1E293B);
  static const Color inputFillDark = Color(0xFF334155);

  // Text Colors - Light
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textTertiaryLight = Color(0xFF94A3B8);

  // Text Colors - Dark
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textTertiaryDark = Color(0xFF64748B);

  // Divider Colors
  static const Color dividerLight = Color(0xFFE2E8F0);
  static const Color dividerDark = Color(0xFF334155);

  // Mood Colors
  static const Color moodExcellent = Color(0xFF10B981);
  static const Color moodAwesome = moodExcellent; // Alias
  static const Color moodGood = Color(0xFF22C55E);
  static const Color moodNeutral = Color(0xFFFACC15);
  static const Color moodBad = Color(0xFFF97316);
  static const Color moodTerrible = Color(0xFFEF4444);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Shadow
  static const Color shadow = Color(0xFF64748B);

  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF6366F1),
      Color(0xFF8B5CF6),
    ],
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF8B5CF6),
      Color(0xFFEC4899),
    ],
  );

  static const LinearGradient warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF97316),
      Color(0xFFFACC15),
    ],
  );

  static const LinearGradient coolGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF06B6D4),
      Color(0xFF3B82F6),
    ],
  );

  // Entry Background Colors
  static const List<Color> entryBackgrounds = [
    Color(0xFFFEF3C7), // Warm yellow
    Color(0xFFDCFCE7), // Light green
    Color(0xFFE0E7FF), // Light indigo
    Color(0xFFFCE7F3), // Light pink
    Color(0xFFCFFAFE), // Light cyan
    Color(0xFFFEE2E2), // Light red
    Color(0xFFEDE9FE), // Light purple
    Color(0xFFFFEDD5), // Light orange
  ];

  // Premium Accent Gradients
  static const LinearGradient sunsetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFF6B6B),
      Color(0xFFFF8E53),
      Color(0xFFFECA57),
    ],
  );

  static const LinearGradient oceanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF667EEA),
      Color(0xFF64B5F6),
      Color(0xFF48D1CC),
    ],
  );

  static const LinearGradient auroraGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF7F7FD5),
      Color(0xFF86A8E7),
      Color(0xFF91EAE4),
    ],
  );

  static const LinearGradient forestGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF134E5E),
      Color(0xFF71B280),
    ],
  );

  static const LinearGradient berryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFED4264),
      Color(0xFFFFEDBC),
    ],
  );

  static const LinearGradient midnightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF232526),
      Color(0xFF414345),
    ],
  );

  // Glass effect colors
  static Color glassLight = Colors.white.withOpacity(0.25);
  static Color glassDark = Colors.white.withOpacity(0.1);
  static Color glassBorder = Colors.white.withOpacity(0.2);

  // Get mood color
  static Color getMoodColor(int moodLevel) {
    switch (moodLevel) {
      case 5:
        return moodExcellent;
      case 4:
        return moodGood;
      case 3:
        return moodNeutral;
      case 2:
        return moodBad;
      case 1:
        return moodTerrible;
      default:
        return moodNeutral;
    }
  }

  // Get mood color with opacity for calendar
  static Color getMoodColorWithOpacity(int moodLevel, {double opacity = 0.3}) {
    return getMoodColor(moodLevel).withOpacity(opacity);
  }
}
