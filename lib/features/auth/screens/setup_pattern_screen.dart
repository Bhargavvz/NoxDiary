import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/secure_storage_service.dart';
import '../../../core/services/encryption_service.dart';
import '../widgets/pattern_lock_widget.dart';

/// Screen for setting up pattern lock authentication
class SetupPatternScreen extends ConsumerStatefulWidget {
  final bool isChangingPattern;

  const SetupPatternScreen({
    super.key,
    this.isChangingPattern = false,
  });

  @override
  ConsumerState<SetupPatternScreen> createState() => _SetupPatternScreenState();
}

class _SetupPatternScreenState extends ConsumerState<SetupPatternScreen> {
  List<int>? _firstPattern;
  bool _isConfirming = false;
  bool _showError = false;
  String _errorMessage = '';

  void _onPatternCompleted(List<int> pattern) {
    if (!_isConfirming) {
      // First pattern entry
      setState(() {
        _firstPattern = pattern;
        _isConfirming = true;
        _showError = false;
      });
    } else {
      // Confirming pattern
      if (_patternsMatch(pattern, _firstPattern!)) {
        _savePattern(pattern);
      } else {
        setState(() {
          _showError = true;
          _errorMessage = 'Patterns do not match. Try again.';
          _firstPattern = null;
          _isConfirming = false;
        });
      }
    }
  }

  bool _patternsMatch(List<int> pattern1, List<int> pattern2) {
    if (pattern1.length != pattern2.length) return false;
    for (int i = 0; i < pattern1.length; i++) {
      if (pattern1[i] != pattern2[i]) return false;
    }
    return true;
  }

  Future<void> _savePattern(List<int> pattern) async {
    final patternHash = pattern.toPatternHash();
    final encryptedHash = EncryptionService.instance.hashPin(patternHash);

    await SecureStorageService.instance.setPattern(encryptedHash);

    if (mounted) {
      if (widget.isChangingPattern) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pattern updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        Navigator.pushReplacementNamed(context, AppRouter.home);
      }
    }
  }

  void _reset() {
    setState(() {
      _firstPattern = null;
      _isConfirming = false;
      _showError = false;
      _errorMessage = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Back button for changing pattern
                if (widget.isChangingPattern)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                const Spacer(),
                // Pattern Icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.pattern_rounded,
                    size: 40,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                // Title
                Text(
                  widget.isChangingPattern
                      ? 'Set New Pattern'
                      : 'Create Your Pattern',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isConfirming
                      ? 'Draw your pattern again to confirm'
                      : 'Draw a pattern with at least 4 dots',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 48),
                // Pattern Lock
                PatternLockWidget(
                  onPatternCompleted: _onPatternCompleted,
                  showError: _showError,
                ),
                // Error message
                if (_showError) ...[
                  const SizedBox(height: 16),
                  Text(
                    _errorMessage,
                    style: TextStyle(
                      color: Colors.red.shade200,
                      fontSize: 14,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                // Reset button
                if (_isConfirming || _showError)
                  TextButton(
                    onPressed: _reset,
                    child: Text(
                      'Reset Pattern',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                      ),
                    ),
                  ),
                const Spacer(),
                // Pattern requirements
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.white.withOpacity(0.7),
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Connect at least 4 dots to create a secure pattern',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
