import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PinInputWidget extends StatelessWidget {
  final String pin;
  final bool showError;
  final Function(String) onPinChanged;
  final bool isLoading;

  const PinInputWidget({
    super.key,
    required this.pin,
    required this.showError,
    required this.onPinChanged,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // PIN Dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (index) {
            final isFilled = index < pin.length;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 12),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isFilled
                    ? Colors.white
                    : Colors.transparent,
                border: Border.all(
                  color: showError
                      ? Colors.red.shade300
                      : Colors.white.withOpacity(0.5),
                  width: 2,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 48),
        // Numeric Keypad
        if (isLoading)
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          )
        else
          _buildNumericKeypad(),
      ],
    );
  }

  Widget _buildNumericKeypad() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildKeypadButton('1'),
            _buildKeypadButton('2'),
            _buildKeypadButton('3'),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildKeypadButton('4'),
            _buildKeypadButton('5'),
            _buildKeypadButton('6'),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildKeypadButton('7'),
            _buildKeypadButton('8'),
            _buildKeypadButton('9'),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(width: 80, height: 80),
            _buildKeypadButton('0'),
            _buildBackspaceButton(),
          ],
        ),
      ],
    );
  }

  Widget _buildKeypadButton(String digit) {
    return GestureDetector(
      onTap: () {
        if (pin.length < 4) {
          HapticFeedback.lightImpact();
          onPinChanged(pin + digit);
        }
      },
      child: Container(
        width: 80,
        height: 80,
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.1),
        ),
        child: Center(
          child: Text(
            digit,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackspaceButton() {
    return GestureDetector(
      onTap: () {
        if (pin.isNotEmpty) {
          HapticFeedback.lightImpact();
          onPinChanged(pin.substring(0, pin.length - 1));
        }
      },
      child: Container(
        width: 80,
        height: 80,
        margin: const EdgeInsets.all(8),
        child: const Center(
          child: Icon(
            Icons.backspace_outlined,
            size: 28,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
