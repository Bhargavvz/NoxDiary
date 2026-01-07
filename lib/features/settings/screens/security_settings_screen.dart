import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_router.dart';
import '../../../core/services/biometric_service.dart';
import '../../../core/services/secure_storage_service.dart';
import '../../../core/theme/app_colors.dart';

class SecuritySettingsScreen extends ConsumerStatefulWidget {
  const SecuritySettingsScreen({super.key});

  @override
  ConsumerState<SecuritySettingsScreen> createState() => _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends ConsumerState<SecuritySettingsScreen> {
  bool _biometricEnabled = false;
  bool _stealthModeEnabled = false;
  bool _decoyPinEnabled = false;
  bool _biometricAvailable = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final secureStorage = SecureStorageService.instance;
    final biometricService = BiometricService.instance;

    final biometricEnabled = await secureStorage.read(AppConstants.keyBiometricEnabled);
    final stealthMode = await secureStorage.read(AppConstants.keyStealthMode);
    final decoyPin = await secureStorage.read(AppConstants.keyDecoyPin);
    final biometricAvailable = await biometricService.isBiometricAvailable();

    if (mounted) {
      setState(() {
        _biometricEnabled = biometricEnabled == 'true';
        _stealthModeEnabled = stealthMode == 'true';
        _decoyPinEnabled = decoyPin != null && decoyPin.isNotEmpty;
        _biometricAvailable = biometricAvailable;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Security')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Security'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // Security Status Card
          _buildSecurityStatusCard(context),
          const SizedBox(height: 24),

          // Authentication Section
          _buildSectionHeader(context, 'Authentication'),
          _buildSettingsTile(
            context,
            icon: Icons.pin_outlined,
            iconColor: AppColors.primary,
            title: 'Change PIN',
            subtitle: 'Update your security PIN',
            onTap: _showChangePinDialog,
          ),
          if (_biometricAvailable)
            _buildSwitchTile(
              context,
              icon: Icons.fingerprint,
              iconColor: AppColors.success,
              title: 'Biometric Unlock',
              subtitle: 'Use fingerprint or face recognition',
              value: _biometricEnabled,
              onChanged: _toggleBiometric,
            ),

          const SizedBox(height: 24),

          // Stealth Mode Section
          _buildSectionHeader(context, 'Stealth Mode'),
          _buildSwitchTile(
            context,
            icon: Icons.visibility_off_outlined,
            iconColor: AppColors.secondary,
            title: 'Stealth Mode',
            subtitle: 'Hide app from recent apps',
            value: _stealthModeEnabled,
            onChanged: _toggleStealthMode,
          ),
          _buildSettingsTile(
            context,
            icon: Icons.error_outline,
            iconColor: AppColors.warning,
            title: 'Fake Crash Screen',
            subtitle: 'Show fake crash when panic button pressed',
            onTap: _showFakeCrashDemo,
          ),

          const SizedBox(height: 24),

          // Decoy Section
          _buildSectionHeader(context, 'Decoy Protection'),
          _buildSwitchTile(
            context,
            icon: Icons.security_outlined,
            iconColor: AppColors.info,
            title: 'Decoy PIN',
            subtitle: 'Set up a decoy PIN that shows fake content',
            value: _decoyPinEnabled,
            onChanged: _toggleDecoyPin,
          ),
          if (_decoyPinEnabled)
            _buildSettingsTile(
              context,
              icon: Icons.edit_outlined,
              iconColor: AppColors.textSecondaryLight,
              title: 'Change Decoy PIN',
              subtitle: 'Update your decoy PIN',
              onTap: _showChangeDecoyPinDialog,
            ),

          const SizedBox(height: 24),

          // Auto-Lock Section
          _buildSectionHeader(context, 'Auto-Lock'),
          _buildSettingsTile(
            context,
            icon: Icons.timer_outlined,
            iconColor: AppColors.moodNeutral,
            title: 'Auto-Lock Timeout',
            subtitle: 'Lock app after inactivity',
            trailing: const Text('Immediately'),
            onTap: _showAutoLockOptions,
          ),

          const SizedBox(height: 32),

          // Security Tips
          _buildSecurityTips(context),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSecurityStatusCard(BuildContext context) {
    final theme = Theme.of(context);
    final securityScore = _calculateSecurityScore();
    final color = securityScore >= 80
        ? AppColors.success
        : securityScore >= 50
            ? AppColors.warning
            : AppColors.error;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$securityScore%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getSecurityStatus(securityScore),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getSecurityMessage(securityScore),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: securityScore / 100,
              backgroundColor: color.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  int _calculateSecurityScore() {
    int score = 40; // Base score for having PIN
    if (_biometricEnabled) score += 20;
    if (_stealthModeEnabled) score += 20;
    if (_decoyPinEnabled) score += 20;
    return score;
  }

  String _getSecurityStatus(int score) {
    if (score >= 80) return 'Excellent Security';
    if (score >= 60) return 'Good Security';
    if (score >= 40) return 'Basic Security';
    return 'Weak Security';
  }

  String _getSecurityMessage(int score) {
    if (score >= 80) return 'Your diary is well protected!';
    if (score >= 60) return 'Consider enabling more features';
    if (score >= 40) return 'Enable biometric for better security';
    return 'Please set up security features';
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

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
        ),
      ),
      trailing: trailing ??
          Icon(
            Icons.chevron_right,
            color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
          ),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
        ),
      ),
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
      ),
    );
  }

  Widget _buildSecurityTips(BuildContext context) {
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
            children: [
              Icon(Icons.lightbulb_outline, color: AppColors.warning, size: 20),
              const SizedBox(width: 8),
              Text(
                'Security Tips',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildTip(context, 'Use a unique PIN that you haven\'t used elsewhere'),
          _buildTip(context, 'Enable biometric for quick & secure access'),
          _buildTip(context, 'Set up a decoy PIN for plausible deniability'),
          _buildTip(context, 'Enable stealth mode for maximum privacy'),
        ],
      ),
    );
  }

  Widget _buildTip(BuildContext context, String tip) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 16,
            color: AppColors.success,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tip,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value) {
      final biometricService = BiometricService.instance;
      final authenticated = await biometricService.authenticate(
        reason: 'Verify your identity to enable biometric unlock',
      );
      if (!authenticated) return;
    }

    await SecureStorageService.instance.write(
      AppConstants.keyBiometricEnabled,
      value.toString(),
    );

    setState(() {
      _biometricEnabled = value;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(value ? 'Biometric unlock enabled' : 'Biometric unlock disabled'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _toggleStealthMode(bool value) async {
    await SecureStorageService.instance.write(
      AppConstants.keyStealthMode,
      value.toString(),
    );

    setState(() {
      _stealthModeEnabled = value;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(value ? 'Stealth mode enabled' : 'Stealth mode disabled'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _toggleDecoyPin(bool value) async {
    if (value) {
      _showSetupDecoyPinDialog();
    } else {
      await SecureStorageService.instance.delete(AppConstants.keyDecoyPin);
      setState(() {
        _decoyPinEnabled = false;
      });
    }
  }

  void _showChangePinDialog() {
    Navigator.pushNamed(context, AppRouter.setupPin, arguments: {'isChange': true});
  }

  void _showSetupDecoyPinDialog() {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Up Decoy PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Create a decoy PIN that shows fake empty content when entered.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Decoy PIN',
                hintText: 'Enter 4-6 digits',
              ),
            ),
            TextField(
              controller: confirmController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
              decoration: const InputDecoration(
                labelText: 'Confirm PIN',
                hintText: 'Re-enter PIN',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (pinController.text.length < 4) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PIN must be at least 4 digits')),
                );
                return;
              }
              if (pinController.text != confirmController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PINs do not match')),
                );
                return;
              }

              await SecureStorageService.instance.write(
                AppConstants.keyDecoyPin,
                pinController.text,
              );

              setState(() {
                _decoyPinEnabled = true;
              });

              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Decoy PIN set up successfully'),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showChangeDecoyPinDialog() {
    _showSetupDecoyPinDialog();
  }

  void _showFakeCrashDemo() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: Material(
          color: Colors.black,
          child: InkWell(
            onLongPress: () => Navigator.pop(context),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 80,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'App has stopped',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Unfortunately, NOXDIARY has stopped.',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[700]!),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'CLOSE APP',
                      style: TextStyle(color: Colors.grey[400]),
                    ),
                  ),
                  const SizedBox(height: 48),
                  Text(
                    'Long press to exit demo',
                    style: TextStyle(
                      color: Colors.grey[800],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAutoLockOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        final options = [
          'Immediately',
          'After 30 seconds',
          'After 1 minute',
          'After 5 minutes',
          'After 15 minutes',
          'Never',
        ];

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Auto-Lock Timeout',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ...options.map((option) => ListTile(
                    title: Text(option),
                    trailing: option == 'Immediately'
                        ? const Icon(Icons.check, color: AppColors.primary)
                        : null,
                    onTap: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Auto-lock set to: $option')),
                      );
                    },
                  )),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
