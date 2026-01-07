import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Pattern Lock Widget for authentication
/// A 3x3 grid pattern lock similar to Android pattern lock
class PatternLockWidget extends StatefulWidget {
  final Function(List<int>) onPatternCompleted;
  final bool showError;
  final int dotCount;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? errorColor;
  final double dotRadius;
  final double lineWidth;

  const PatternLockWidget({
    super.key,
    required this.onPatternCompleted,
    this.showError = false,
    this.dotCount = 9,
    this.activeColor,
    this.inactiveColor,
    this.errorColor,
    this.dotRadius = 12,
    this.lineWidth = 4,
  });

  @override
  State<PatternLockWidget> createState() => _PatternLockWidgetState();
}

class _PatternLockWidgetState extends State<PatternLockWidget>
    with SingleTickerProviderStateMixin {
  final List<int> _selectedDots = [];
  Offset? _currentPosition;
  bool _isDrawing = false;

  late AnimationController _errorController;
  late Animation<double> _errorAnimation;

  @override
  void initState() {
    super.initState();
    _errorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _errorAnimation = Tween<double>(begin: 0, end: 24)
        .chain(CurveTween(curve: Curves.elasticIn))
        .animate(_errorController);
  }

  @override
  void didUpdateWidget(PatternLockWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showError && !oldWidget.showError) {
      _errorController.forward(from: 0);
      HapticFeedback.heavyImpact();
    }
  }

  @override
  void dispose() {
    _errorController.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    setState(() {
      _selectedDots.clear();
      _isDrawing = true;
      _currentPosition = details.localPosition;
    });
    _checkDotHit(details.localPosition);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_isDrawing) return;
    setState(() {
      _currentPosition = details.localPosition;
    });
    _checkDotHit(details.localPosition);
  }

  void _onPanEnd(DragEndDetails details) {
    setState(() {
      _isDrawing = false;
      _currentPosition = null;
    });

    if (_selectedDots.length >= 4) {
      widget.onPatternCompleted(List.from(_selectedDots));
    } else {
      // Pattern too short
      HapticFeedback.lightImpact();
      setState(() {
        _selectedDots.clear();
      });
    }
  }

  void _checkDotHit(Offset position) {
    final size = context.size;
    if (size == null) return;

    final dotPositions = _getDotPositions(size);
    for (int i = 0; i < dotPositions.length; i++) {
      if (_selectedDots.contains(i)) continue;

      final distance = (dotPositions[i] - position).distance;
      if (distance < widget.dotRadius * 2) {
        setState(() {
          _selectedDots.add(i);
        });
        HapticFeedback.selectionClick();
        break;
      }
    }
  }

  List<Offset> _getDotPositions(Size size) {
    final positions = <Offset>[];
    final cellWidth = size.width / 3;
    final cellHeight = size.height / 3;

    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        positions.add(Offset(
          cellWidth * col + cellWidth / 2,
          cellHeight * row + cellHeight / 2,
        ));
      }
    }
    return positions;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = widget.activeColor ?? theme.colorScheme.primary;
    final inactiveColor = widget.inactiveColor ?? Colors.white.withOpacity(0.3);
    final errorColor = widget.errorColor ?? Colors.red;

    return AnimatedBuilder(
      animation: _errorAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(
            _errorAnimation.value *
                ((_errorController.value - 0.5).abs() - 0.5) *
                2,
            0,
          ),
          child: child,
        );
      },
      child: GestureDetector(
        onPanStart: _onPanStart,
        onPanUpdate: _onPanUpdate,
        onPanEnd: _onPanEnd,
        child: Container(
          width: 300,
          height: 300,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.15),
                Colors.white.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: activeColor.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: CustomPaint(
            painter: _PatternPainter(
              selectedDots: _selectedDots,
              currentPosition: _currentPosition,
              isDrawing: _isDrawing,
              activeColor: widget.showError ? errorColor : activeColor,
              inactiveColor: inactiveColor,
              dotRadius: widget.dotRadius,
              lineWidth: widget.lineWidth,
            ),
          ),
        ),
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  final List<int> selectedDots;
  final Offset? currentPosition;
  final bool isDrawing;
  final Color activeColor;
  final Color inactiveColor;
  final double dotRadius;
  final double lineWidth;

  _PatternPainter({
    required this.selectedDots,
    required this.currentPosition,
    required this.isDrawing,
    required this.activeColor,
    required this.inactiveColor,
    required this.dotRadius,
    required this.lineWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final dotPositions = _getDotPositions(size);

    // Draw lines between selected dots
    if (selectedDots.length > 1) {
      final linePaint = Paint()
        ..color = activeColor
        ..strokeWidth = lineWidth
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final path = Path();
      path.moveTo(
        dotPositions[selectedDots[0]].dx,
        dotPositions[selectedDots[0]].dy,
      );

      for (int i = 1; i < selectedDots.length; i++) {
        path.lineTo(
          dotPositions[selectedDots[i]].dx,
          dotPositions[selectedDots[i]].dy,
        );
      }

      canvas.drawPath(path, linePaint);
    }

    // Draw line to current position while dragging
    if (isDrawing && currentPosition != null && selectedDots.isNotEmpty) {
      final lastDotPosition = dotPositions[selectedDots.last];
      final linePaint = Paint()
        ..color = activeColor.withOpacity(0.5)
        ..strokeWidth = lineWidth
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      canvas.drawLine(lastDotPosition, currentPosition!, linePaint);
    }

    // Draw dots
    for (int i = 0; i < dotPositions.length; i++) {
      final isSelected = selectedDots.contains(i);
      final position = dotPositions[i];

      // Outer circle
      final outerPaint = Paint()
        ..color = isSelected ? activeColor.withOpacity(0.3) : Colors.transparent
        ..style = PaintingStyle.fill;

      if (isSelected) {
        canvas.drawCircle(position, dotRadius * 2, outerPaint);
      }

      // Inner circle
      final innerPaint = Paint()
        ..color = isSelected ? activeColor : inactiveColor
        ..style = PaintingStyle.fill;

      canvas.drawCircle(position, dotRadius, innerPaint);

      // Center dot for selected
      if (isSelected) {
        final centerPaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill;

        canvas.drawCircle(position, dotRadius * 0.4, centerPaint);
      }
    }
  }

  List<Offset> _getDotPositions(Size size) {
    final positions = <Offset>[];
    final cellWidth = size.width / 3;
    final cellHeight = size.height / 3;

    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        positions.add(Offset(
          cellWidth * col + cellWidth / 2,
          cellHeight * row + cellHeight / 2,
        ));
      }
    }
    return positions;
  }

  @override
  bool shouldRepaint(covariant _PatternPainter oldDelegate) {
    return selectedDots != oldDelegate.selectedDots ||
        currentPosition != oldDelegate.currentPosition ||
        isDrawing != oldDelegate.isDrawing ||
        activeColor != oldDelegate.activeColor;
  }
}

/// Extension to convert pattern to hash string
extension PatternExtension on List<int> {
  String toPatternHash() {
    return map((i) => i.toString()).join('-');
  }
}
