import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';

enum BackupProvider { none, googleDrive, firebase, supabase }

class BackupSettingsScreen extends ConsumerStatefulWidget {
  const BackupSettingsScreen({super.key});

  @override
  ConsumerState<BackupSettingsScreen> createState() => _BackupSettingsScreenState();
}

class _BackupSettingsScreenState extends ConsumerState<BackupSettingsScreen> {
  BackupProvider _selectedProvider = BackupProvider.none;
  bool _autoBackupEnabled = false;
  String _lastBackupTime = 'Never';
  int _entryCount = 0;
  bool _isBackingUp = false;
  bool _isRestoring = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup & Sync'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // Zero-Knowledge Banner
          _buildSecurityBanner(context),
          const SizedBox(height: 24),

          // Backup Status Card
          _buildBackupStatusCard(context),
          const SizedBox(height: 24),

          // Cloud Provider Section
          _buildSectionHeader(context, 'Cloud Provider'),
          const SizedBox(height: 8),
          _buildProviderSelector(context),
          const SizedBox(height: 24),

          // Auto Backup Section
          if (_selectedProvider != BackupProvider.none) ...[
            _buildSectionHeader(context, 'Auto Backup'),
            _buildAutoBackupTile(context),
            const SizedBox(height: 24),

            // Manual Backup Section
            _buildSectionHeader(context, 'Manual Backup'),
            _buildManualBackupOptions(context),
            const SizedBox(height: 24),
          ],

          // Local Backup Section
          _buildSectionHeader(context, 'Local Backup'),
          _buildLocalBackupOptions(context),
          const SizedBox(height: 32),

          // Info Section
          _buildInfoSection(context),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSecurityBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.success.withOpacity(0.1),
            AppColors.info.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lock, color: AppColors.success, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Zero-Knowledge Encryption',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Your data is encrypted before leaving your device. '
                  'We cannot read your diary entries.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackupStatusCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatusItem(
                context,
                icon: Icons.cloud_done_outlined,
                label: 'Last Backup',
                value: _lastBackupTime,
                color: _lastBackupTime == 'Never' ? AppColors.warning : AppColors.success,
              ),
              Container(
                width: 1,
                height: 50,
                color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
              ),
              _buildStatusItem(
                context,
                icon: Icons.article_outlined,
                label: 'Entries',
                value: '$_entryCount',
                color: AppColors.primary,
              ),
              Container(
                width: 1,
                height: 50,
                color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
              ),
              _buildStatusItem(
                context,
                icon: _selectedProvider == BackupProvider.none
                    ? Icons.cloud_off_outlined
                    : Icons.cloud_outlined,
                label: 'Status',
                value: _selectedProvider == BackupProvider.none ? 'Offline' : 'Connected',
                color: _selectedProvider == BackupProvider.none
                    ? AppColors.textSecondaryLight
                    : AppColors.success,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          ),
        ),
      ],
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

  Widget _buildProviderSelector(BuildContext context) {
    final providers = [
      _ProviderOption(
        provider: BackupProvider.googleDrive,
        icon: Icons.add_to_drive,
        name: 'Google Drive',
        description: 'Sync with your Google account',
        color: const Color(0xFF4285F4),
      ),
      _ProviderOption(
        provider: BackupProvider.firebase,
        icon: Icons.local_fire_department,
        name: 'Firebase',
        description: 'Real-time sync with Firebase',
        color: const Color(0xFFFFCA28),
      ),
      _ProviderOption(
        provider: BackupProvider.supabase,
        icon: Icons.bolt,
        name: 'Supabase',
        description: 'Open-source backend',
        color: const Color(0xFF3ECF8E),
      ),
    ];

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: providers.map((option) {
          final isSelected = _selectedProvider == option.provider;
          return GestureDetector(
            onTap: () => _selectProvider(option.provider),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? option.color : (isDark ? AppColors.dividerDark : AppColors.dividerLight),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: option.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(option.icon, color: option.color, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          option.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: option.color,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check, color: Colors.white, size: 16),
                    )
                  else
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
                          width: 2,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAutoBackupTile(BuildContext context) {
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
      child: Column(
        children: [
          ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.autorenew, color: AppColors.primary, size: 22),
            ),
            title: const Text('Auto Backup'),
            subtitle: const Text('Automatically backup when entries change'),
            trailing: Switch.adaptive(
              value: _autoBackupEnabled,
              onChanged: (value) {
                setState(() {
                  _autoBackupEnabled = value;
                });
              },
              activeColor: AppColors.primary,
            ),
          ),
          if (_autoBackupEnabled) ...[
            const Divider(height: 1),
            ListTile(
              leading: const SizedBox(width: 40),
              title: const Text('Backup Frequency'),
              trailing: DropdownButton<String>(
                value: 'Daily',
                underline: const SizedBox(),
                items: ['Instantly', 'Hourly', 'Daily', 'Weekly']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {},
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildManualBackupOptions(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildActionButton(
              context,
              icon: Icons.cloud_upload_outlined,
              label: 'Backup Now',
              color: AppColors.primary,
              isLoading: _isBackingUp,
              onTap: _performBackup,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionButton(
              context,
              icon: Icons.cloud_download_outlined,
              label: 'Restore',
              color: AppColors.secondary,
              isLoading: _isRestoring,
              onTap: _performRestore,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required bool isLoading,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            if (isLoading)
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              )
            else
              Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocalBackupOptions(BuildContext context) {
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
      child: Column(
        children: [
          ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.folder_outlined, color: AppColors.info, size: 22),
            ),
            title: const Text('Export to File'),
            subtitle: const Text('Save encrypted backup to device'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _exportToFile,
          ),
          const Divider(height: 1),
          ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.upload_file_outlined, color: AppColors.warning, size: 22),
            ),
            title: const Text('Import from File'),
            subtitle: const Text('Restore from local backup file'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _importFromFile,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context) {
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
              Icon(Icons.info_outline, color: AppColors.info, size: 20),
              const SizedBox(width: 8),
              Text(
                'About Backup',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoItem(
            context,
            '🔐',
            'End-to-end encrypted',
            'Your data is encrypted with your PIN before upload',
          ),
          _buildInfoItem(
            context,
            '🔄',
            'Cross-device sync',
            'Access your diary from multiple devices',
          ),
          _buildInfoItem(
            context,
            '📱',
            'Offline-first',
            'Works without internet, syncs when connected',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String emoji, String title, String subtitle) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _selectProvider(BackupProvider provider) {
    if (_selectedProvider == provider) {
      setState(() {
        _selectedProvider = BackupProvider.none;
      });
    } else {
      _showConnectDialog(provider);
    }
  }

  void _showConnectDialog(BackupProvider provider) {
    final providerName = provider == BackupProvider.googleDrive
        ? 'Google Drive'
        : provider == BackupProvider.firebase
            ? 'Firebase'
            : 'Supabase';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Connect to $providerName'),
        content: Text(
          'This will allow NOXDIARY to securely backup your encrypted diary entries to $providerName.\n\n'
          'Your data is encrypted before leaving your device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _selectedProvider = provider;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Connected to $providerName'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('Connect'),
          ),
        ],
      ),
    );
  }

  Future<void> _performBackup() async {
    setState(() {
      _isBackingUp = true;
    });

    // Simulate backup
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isBackingUp = false;
      _lastBackupTime = 'Just now';
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Backup completed successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _performRestore() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore from Backup'),
        content: const Text(
          'This will replace all current data with the backup. '
          'Are you sure you want to continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.warning),
            child: const Text('Restore'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isRestoring = true;
    });

    // Simulate restore
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isRestoring = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Restore completed successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _exportToFile() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Exporting encrypted backup...')),
    );
  }

  void _importFromFile() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Select backup file to import...')),
    );
  }
}

class _ProviderOption {
  final BackupProvider provider;
  final IconData icon;
  final String name;
  final String description;
  final Color color;

  _ProviderOption({
    required this.provider,
    required this.icon,
    required this.name,
    required this.description,
    required this.color,
  });
}
