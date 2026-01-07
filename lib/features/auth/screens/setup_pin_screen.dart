import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/secure_storage_service.dart';
import '../../../core/services/encryption_service.dart';
import '../widgets/pin_input_widget.dart';

class SetupPinScreen extends StatefulWidget {
  const SetupPinScreen({super.key});

  @override
  State<SetupPinScreen> createState() => _SetupPinScreenState();
}

class _SetupPinScreenState extends State<SetupPinScreen> {
  String _pin = '';
  String _confirmPin = '';
  bool _isConfirming = false;
  bool _showError = false;
  bool _isLoading = false;

  void _onPinChanged(String pin) {
    setState(() {
      _showError = false;
      if (_isConfirming) {
        _confirmPin = pin;
      } else {
        _pin = pin;
      }
    });

    if (pin.length == 4) {
      if (_isConfirming) {
        _verifyAndSavePin();
      } else {
        _moveToConfirm();
      }
    }
  }

  void _moveToConfirm() {
    setState(() {
      _isConfirming = true;
    });
  }

  Future<void> _verifyAndSavePin() async {
    if (_pin != _confirmPin) {
      setState(() {
        _showError = true;
        _confirmPin = '';
      });
      HapticFeedback.heavyImpact();
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final encryptionService = EncryptionService.instance;
      final hashedPin = encryptionService.hashPin(_pin);
      await SecureStorageService.instance.setPin(hashedPin);

      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRouter.home);
      }
    } catch (e) {
      setState(() {
        _showError = true;
        _isLoading = false;
      });
    }
  }

  void _goBack() {
    if (_isConfirming) {
      setState(() {
        _isConfirming = false;
        _confirmPin = '';
        _showError = false;
      });
    }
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
                // Back button (only when confirming)
                Align(
                  alignment: Alignment.centerLeft,
                  child: _isConfirming
                      ? IconButton(
                          onPressed: _goBack,
                          icon: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                        )
                      : const SizedBox(height: 48),
                ),
                const Spacer(),
                // Lock Icon
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isConfirming
                        ? Icons.lock_outline_rounded
                        : Icons.lock_open_rounded,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),
                // Title
                Text(
                  _isConfirming ? 'Confirm Your PIN' : 'Create Your PIN',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _isConfirming
                      ? 'Re-enter your PIN to confirm'
                      : 'Set up a 4-digit PIN to secure your diary',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
                // PIN Input
                PinInputWidget(
                  pin: _isConfirming ? _confirmPin : _pin,
                  showError: _showError,
                  onPinChanged: _onPinChanged,
                  isLoading: _isLoading,
                ),
                if (_showError) ...[
                  const SizedBox(height: 16),
                  Text(
                    'PINs do not match. Please try again.',
                    style: TextStyle(
                      color: Colors.red.shade200,
                      fontSize: 14,
                    ),
                  ),
                ],
                const Spacer(),
                // Progress indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildProgressDot(isActive: true),
                    const SizedBox(width: 8),
                    _buildProgressDot(isActive: _isConfirming),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressDot({required bool isActive}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isActive ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.white.withOpacity(0.4),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
