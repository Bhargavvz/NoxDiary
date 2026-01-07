import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_colors.dart';
import '../providers/settings_provider.dart';

class ThemeSettingsScreen extends ConsumerWidget {
  const ThemeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final settings = ref.watch(settingsNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // Theme Mode Section
          _buildSectionHeader(context, 'Appearance'),
          const SizedBox(height: 8),
          _buildThemeModeSelector(context, ref, settings),
          const SizedBox(height: 24),

          // AMOLED Option
          if (settings.themeMode == ThemeMode.dark)
            _buildAmoledOption(context, ref, settings),

          // Font Section
          _buildSectionHeader(context, 'Typography'),
          const SizedBox(height: 8),
          _buildFontSelector(context, ref, settings),
          const SizedBox(height: 24),

          // Preview Section
          _buildSectionHeader(context, 'Preview'),
          const SizedBox(height: 8),
          _buildPreviewCard(context, settings),
          const SizedBox(height: 32),

          // Accent Color Section
          _buildSectionHeader(context, 'Accent Color'),
          const SizedBox(height: 8),
          _buildAccentColorSelector(context),
          const SizedBox(height: 32),
        ],
      ),
    );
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

  Widget _buildThemeModeSelector(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) {
    final themes = [
      _ThemeOption(
        mode: ThemeMode.light,
        icon: Icons.light_mode,
        label: 'Light',
        description: 'Bright and clean',
        gradient: const LinearGradient(
          colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
        ),
      ),
      _ThemeOption(
        mode: ThemeMode.dark,
        icon: Icons.dark_mode,
        label: 'Dark',
        description: 'Easy on the eyes',
        gradient: const LinearGradient(
          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
        ),
      ),
      _ThemeOption(
        mode: ThemeMode.system,
        icon: Icons.settings_brightness,
        label: 'System',
        description: 'Follow system theme',
        gradient: AppColors.primaryGradient,
      ),
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: themes.map((option) {
          final isSelected = settings.themeMode == option.mode;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                ref.read(settingsNotifierProvider.notifier).setThemeMode(option.mode);
              },
              child: Container(
                margin: EdgeInsets.only(
                  right: option.mode != ThemeMode.system ? 8 : 0,
                ),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: option.gradient,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                    width: 2,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  children: [
                    Icon(
                      option.icon,
                      color: option.mode == ThemeMode.light
                          ? AppColors.textPrimaryLight
                          : Colors.white,
                      size: 28,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      option.label,
                      style: TextStyle(
                        color: option.mode == ThemeMode.light
                            ? AppColors.textPrimaryLight
                            : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      option.description,
                      style: TextStyle(
                        color: option.mode == ThemeMode.light
                            ? AppColors.textSecondaryLight
                            : Colors.white70,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (isSelected) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Active',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAmoledOption(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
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
                color: Colors.black,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: const Center(
                child: Text('A', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            title: const Text('AMOLED Dark'),
            subtitle: const Text('Pure black for OLED screens'),
            trailing: Switch.adaptive(
              value: settings.useAmoledDark,
              onChanged: (value) {
                ref.read(settingsNotifierProvider.notifier).setAmoledDark(value);
              },
              activeColor: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildFontSelector(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) {
    final fonts = [
      _FontOption('Poppins', GoogleFonts.poppins().fontFamily!),
      _FontOption('Inter', GoogleFonts.inter().fontFamily!),
      _FontOption('Roboto', GoogleFonts.roboto().fontFamily!),
      _FontOption('Lato', GoogleFonts.lato().fontFamily!),
      _FontOption('Nunito', GoogleFonts.nunito().fontFamily!),
      _FontOption('Merriweather', GoogleFonts.merriweather().fontFamily!),
      _FontOption('Dancing Script', GoogleFonts.dancingScript().fontFamily!),
      _FontOption('Caveat', GoogleFonts.caveat().fontFamily!),
    ];

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 100,
      margin: const EdgeInsets.only(left: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: fonts.length,
        itemBuilder: (context, index) {
          final font = fonts[index];
          final isSelected = settings.fontFamily == font.family ||
              (settings.fontFamily == 'Poppins' && index == 0);

          return GestureDetector(
            onTap: () {
              ref.read(settingsNotifierProvider.notifier).setFontFamily(font.family);
            },
            child: Container(
              width: 100,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.primary : (isDark ? AppColors.dividerDark : AppColors.dividerLight),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Aa',
                    style: TextStyle(
                      fontFamily: font.family,
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? AppColors.primary : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    font.name,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 10,
                      color: isSelected
                          ? AppColors.primary
                          : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPreviewCard(BuildContext context, AppSettings settings) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.moodGood.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('😊', style: TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'A Beautiful Day',
                      style: TextStyle(
                        fontFamily: settings.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'January 7, 2026',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.favorite,
                color: AppColors.error,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Today was amazing! The sun was shining and I felt so grateful for everything in my life. '
            'This is how your diary entries will look with the selected font.',
            style: TextStyle(
              fontFamily: settings.fontFamily,
              fontSize: 14,
              height: 1.5,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              _buildPreviewTag('Personal', AppColors.primary),
              _buildPreviewTag('Gratitude', AppColors.success),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildAccentColorSelector(BuildContext context) {
    final colors = [
      _AccentColor('Indigo', AppColors.primary),
      _AccentColor('Purple', const Color(0xFF8B5CF6)),
      _AccentColor('Pink', const Color(0xFFEC4899)),
      _AccentColor('Blue', const Color(0xFF3B82F6)),
      _AccentColor('Cyan', const Color(0xFF06B6D4)),
      _AccentColor('Teal', const Color(0xFF14B8A6)),
      _AccentColor('Green', const Color(0xFF22C55E)),
      _AccentColor('Orange', const Color(0xFFF97316)),
    ];

    return Container(
      height: 60,
      margin: const EdgeInsets.only(left: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: colors.length,
        itemBuilder: (context, index) {
          final accent = colors[index];
          final isSelected = index == 0; // Default selected

          return GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${accent.name} theme coming soon!'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            child: Container(
              width: 50,
              height: 50,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: accent.color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.transparent,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.color.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 24)
                  : null,
            ),
          );
        },
      ),
    );
  }
}

class _ThemeOption {
  final ThemeMode mode;
  final IconData icon;
  final String label;
  final String description;
  final Gradient gradient;

  _ThemeOption({
    required this.mode,
    required this.icon,
    required this.label,
    required this.description,
    required this.gradient,
  });
}

class _FontOption {
  final String name;
  final String family;

  _FontOption(this.name, this.family);
}

class _AccentColor {
  final String name;
  final Color color;

  _AccentColor(this.name, this.color);
}
