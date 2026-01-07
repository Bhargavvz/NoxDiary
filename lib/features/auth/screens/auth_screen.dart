import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/secure_storage_service.dart';
import '../../../core/services/biometric_service.dart';
import '../../../core/services/encryption_service.dart';
import '../../../core/services/stealth_service.dart';
import '../widgets/pin_input_widget.dart';
import '../widgets/pattern_lock_widget.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with SingleTickerProviderStateMixin {
  String _enteredPin = '';
  bool _isLoading = false;
  bool _showError = false;
  int _failedAttempts = 0;
  bool _biometricAvailable = false;
  String _authMethod = 'pin'; // 'pin' or 'pattern'

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 24)
        .chain(CurveTween(curve: Curves.elasticIn))
        .animate(_shakeController);

    _loadAuthMethod();
    _checkBiometricAvailability();
  }

  Future<void> _loadAuthMethod() async {
    final method = await SecureStorageService.instance.getAuthMethod();
    setState(() {
      _authMethod = method;
    });
  }

  Future<void> _checkBiometricAvailability() async {
    final biometricService = BiometricService.instance;
    final canCheck = await biometricService.canCheckBiometrics();
    final isSupported = await biometricService.isDeviceSupported();
    final isEnabled = await SecureStorageService.instance.isBiometricEnabled();

    setState(() {
      _biometricAvailable = canCheck && isSupported && isEnabled;
    });

    if (_biometricAvailable) {
      _authenticateWithBiometrics();
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    final success = await BiometricService.instance.authenticate(
      reason: 'Authenticate to access your diary',
    );

    if (success && mounted) {
      _navigateToHome();
    }
  }

  void _onPinChanged(String pin) {
    setState(() {
      _enteredPin = pin;
      _showError = false;
    });

    if (pin.length == 4) {
      _verifyPin();
    }
  }

  Future<void> _onPatternCompleted(List<int> pattern) async {
    setState(() {
      _isLoading = true;
      _showError = false;
    });

    final patternHash = pattern.toPatternHash();
    final secureStorage = SecureStorageService.instance;
    final storedPattern = await secureStorage.getPattern();
    final decoyPattern = await secureStorage.getDecoyPattern();

    // Check for decoy pattern first
    if (decoyPattern != null && patternHash == decoyPattern) {
      if (mounted) {
        _navigateToHome(isDecoy: true);
      }
      return;
    }

    // Verify main pattern
    final encryptionService = EncryptionService.instance;
    final hashedPattern = encryptionService.hashPin(patternHash);

    if (hashedPattern == storedPattern) {
      if (mounted) {
        _navigateToHome();
      }
    } else {
      _handleFailedAttempt();
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _verifyPin() async {
    setState(() {
      _isLoading = true;
    });

    final secureStorage = SecureStorageService.instance;
    final storedPin = await secureStorage.getPin();
    final decoyPin = await secureStorage.getDecoyPin();

    // Check for decoy PIN first
    if (decoyPin != null && _enteredPin == decoyPin) {
      // Show decoy content
      if (mounted) {
        _navigateToHome(isDecoy: true);
      }
      return;
    }

    // Verify main PIN
    final encryptionService = EncryptionService.instance;
    final enteredPinHash = encryptionService.hashPin(_enteredPin);

    if (enteredPinHash == storedPin) {
      if (mounted) {
        _navigateToHome();
      }
    } else {
      _handleFailedAttempt();
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _handleFailedAttempt() {
    _failedAttempts++;
    setState(() {
      _showError = true;
      _enteredPin = '';
    });

    _shakeController.forward(from: 0);
    HapticFeedback.heavyImpact();

    // Check for stealth mode trigger
    if (_failedAttempts >= 5 && StealthService.instance.shouldShowFakeCrash()) {
      _showFakeCrash();
    }
  }

  void _showFakeCrash() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('App Crashed'),
        content: const Text(
          'NOXDIARY has stopped working. Please try again later.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              SystemNavigator.pop();
            },
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _navigateToHome({bool isDecoy = false}) {
    // Update last active time
    SecureStorageService.instance.setLastActiveTime();
    
    Navigator.pushReplacementNamed(
      context,
      AppRouter.home,
      arguments: {'isDecoy': isDecoy},
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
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
                    _authMethod == 'pattern'
                        ? Icons.pattern_rounded
                        : Icons.lock_outline_rounded,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 32),
                // Title
                const Text(
                  'Welcome Back',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _authMethod == 'pattern'
                      ? 'Draw your pattern to unlock'
                      : 'Enter your PIN to unlock',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 48),
                // Auth Input (PIN or Pattern)
                if (_authMethod == 'pattern')
                  PatternLockWidget(
                    onPatternCompleted: _onPatternCompleted,
                    showError: _showError,
                  )
                else
                  AnimatedBuilder(
                    animation: _shakeAnimation,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(
                          _shakeAnimation.value *
                              ((_shakeController.value - 0.5).abs() - 0.5) *
                              2,
                          0,
                        ),
                        child: child,
                      );
                    },
                    child: PinInputWidget(
                      pin: _enteredPin,
                      showError: _showError,
                      onPinChanged: _onPinChanged,
                      isLoading: _isLoading,
                    ),
                  ),
                if (_showError) ...[
                  const SizedBox(height: 16),
                  Text(
                    _authMethod == 'pattern'
                        ? 'Incorrect pattern. Please try again.'
                        : 'Incorrect PIN. Please try again.',
                    style: TextStyle(
                      color: Colors.red.shade200,
                      fontSize: 14,
                    ),
                  ),
                ],
                const Spacer(),
                // Biometric Button
                if (_biometricAvailable)
                  TextButton.icon(
                    onPressed: _authenticateWithBiometrics,
                    icon: const Icon(
                      Icons.fingerprint,
                      color: Colors.white,
                      size: 28,
                    ),
                    label: Text(
                      'Use Biometrics',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                      ),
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
