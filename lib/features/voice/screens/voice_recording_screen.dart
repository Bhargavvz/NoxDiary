import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';

enum RecordingState { idle, recording, paused, stopped }

class VoiceRecordingScreen extends ConsumerStatefulWidget {
  const VoiceRecordingScreen({super.key});

  @override
  ConsumerState<VoiceRecordingScreen> createState() => _VoiceRecordingScreenState();
}

class _VoiceRecordingScreenState extends ConsumerState<VoiceRecordingScreen>
    with SingleTickerProviderStateMixin {
  RecordingState _recordingState = RecordingState.idle;
  Duration _recordingDuration = Duration.zero;
  Timer? _timer;
  late AnimationController _pulseController;
  bool _isTranscribing = false;
  String _transcribedText = '';
  List<double> _waveformData = [];
  Timer? _waveformTimer;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _waveformTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Recording'),
        centerTitle: true,
        actions: [
          if (_recordingState == RecordingState.stopped && _transcribedText.isNotEmpty)
            TextButton(
              onPressed: _saveRecording,
              child: const Text('Save'),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Recording Visualization
            Expanded(
              flex: 2,
              child: _buildVisualization(context),
            ),

            // Timer Display
            _buildTimerDisplay(context),

            // Transcription Preview
            if (_transcribedText.isNotEmpty || _isTranscribing)
              _buildTranscriptionPreview(context),

            // Controls
            Expanded(
              flex: 1,
              child: _buildControls(context),
            ),

            // Tips
            _buildTips(context),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildVisualization(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
        ),
      ),
      child: _recordingState == RecordingState.recording
          ? _buildWaveform(context)
          : _buildIdleState(context),
    );
  }

  Widget _buildIdleState(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Container(
                width: 120 + (_pulseController.value * 20),
                height: 120 + (_pulseController.value * 20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _recordingState == RecordingState.idle
                      ? AppColors.primary.withOpacity(0.1)
                      : (_recordingState == RecordingState.paused
                          ? AppColors.warning.withOpacity(0.1)
                          : AppColors.success.withOpacity(0.1)),
                ),
                child: Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: _recordingState == RecordingState.idle
                          ? AppColors.primaryGradient
                          : (_recordingState == RecordingState.paused
                              ? AppColors.warmGradient
                              : const LinearGradient(
                                  colors: [AppColors.success, AppColors.moodGood],
                                )),
                    ),
                    child: Icon(
                      _recordingState == RecordingState.idle
                          ? Icons.mic
                          : (_recordingState == RecordingState.paused
                              ? Icons.pause
                              : Icons.check),
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            _getStateMessage(),
            style: theme.textTheme.titleMedium?.copyWith(
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveform(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: CustomPaint(
        painter: _WaveformPainter(
          waveformData: _waveformData,
          color: AppColors.primary,
          isDark: isDark,
        ),
        size: Size.infinite,
      ),
    );
  }

  Widget _buildTimerDisplay(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(
            _formatDuration(_recordingDuration),
            style: theme.textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.w300,
              fontFamily: 'monospace',
              color: _recordingState == RecordingState.recording
                  ? AppColors.error
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          if (_recordingState == RecordingState.recording)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Recording',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTranscriptionPreview(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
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
              Icon(
                Icons.text_fields,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Transcription',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (_isTranscribing)
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _isTranscribing
                ? 'Transcribing your voice...'
                : (_transcribedText.isEmpty
                    ? 'No transcription available'
                    : _transcribedText),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              fontStyle: _isTranscribing ? FontStyle.italic : null,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildControls(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Cancel/Delete Button
          if (_recordingState != RecordingState.idle)
            _buildControlButton(
              context,
              icon: Icons.delete_outline,
              label: 'Delete',
              color: AppColors.error,
              onPressed: _cancelRecording,
            )
          else
            const SizedBox(width: 80),

          // Main Record Button
          _buildMainRecordButton(context),

          // Pause/Resume Button
          if (_recordingState == RecordingState.recording ||
              _recordingState == RecordingState.paused)
            _buildControlButton(
              context,
              icon: _recordingState == RecordingState.paused
                  ? Icons.play_arrow
                  : Icons.pause,
              label: _recordingState == RecordingState.paused ? 'Resume' : 'Pause',
              color: AppColors.warning,
              onPressed: _togglePause,
            )
          else if (_recordingState == RecordingState.stopped)
            _buildControlButton(
              context,
              icon: Icons.replay,
              label: 'Re-record',
              color: AppColors.info,
              onPressed: _startRecording,
            )
          else
            const SizedBox(width: 80),
        ],
      ),
    );
  }

  Widget _buildMainRecordButton(BuildContext context) {
    final isRecording = _recordingState == RecordingState.recording ||
        _recordingState == RecordingState.paused;

    return GestureDetector(
      onTap: isRecording ? _stopRecording : _startRecording,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isRecording
              ? const LinearGradient(colors: [AppColors.error, Color(0xFFFF6B6B)])
              : AppColors.primaryGradient,
          boxShadow: [
            BoxShadow(
              color: (isRecording ? AppColors.error : AppColors.primary).withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          isRecording ? Icons.stop : Icons.mic,
          color: Colors.white,
          size: 36,
        ),
      ),
    );
  }

  Widget _buildControlButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onPressed,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Icon(icon, color: color),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTips(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.info.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb_outline, color: AppColors.info, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Speak clearly for better transcription. Your voice will be converted to text automatically.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStateMessage() {
    switch (_recordingState) {
      case RecordingState.idle:
        return 'Tap to start recording';
      case RecordingState.recording:
        return 'Recording...';
      case RecordingState.paused:
        return 'Paused';
      case RecordingState.stopped:
        return 'Recording complete';
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    final milliseconds = ((duration.inMilliseconds % 1000) ~/ 10).toString().padLeft(2, '0');
    return '$minutes:$seconds.$milliseconds';
  }

  void _startRecording() {
    setState(() {
      _recordingState = RecordingState.recording;
      _recordingDuration = Duration.zero;
      _transcribedText = '';
      _waveformData = [];
    });

    // Start timer
    _timer = Timer.periodic(const Duration(milliseconds: 10), (timer) {
      setState(() {
        _recordingDuration += const Duration(milliseconds: 10);
      });
    });

    // Simulate waveform data
    _waveformTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      setState(() {
        _waveformData.add(math.Random().nextDouble());
        if (_waveformData.length > 100) {
          _waveformData.removeAt(0);
        }
      });
    });

    // TODO: Start actual recording with record package
  }

  void _stopRecording() {
    _timer?.cancel();
    _waveformTimer?.cancel();

    setState(() {
      _recordingState = RecordingState.stopped;
    });

    // Simulate transcription
    _transcribeAudio();
  }

  void _togglePause() {
    if (_recordingState == RecordingState.recording) {
      _timer?.cancel();
      _waveformTimer?.cancel();
      setState(() {
        _recordingState = RecordingState.paused;
      });
    } else if (_recordingState == RecordingState.paused) {
      _timer = Timer.periodic(const Duration(milliseconds: 10), (timer) {
        setState(() {
          _recordingDuration += const Duration(milliseconds: 10);
        });
      });
      _waveformTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
        setState(() {
          _waveformData.add(math.Random().nextDouble());
          if (_waveformData.length > 100) {
            _waveformData.removeAt(0);
          }
        });
      });
      setState(() {
        _recordingState = RecordingState.recording;
      });
    }
  }

  void _cancelRecording() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Recording?'),
        content: const Text('This will discard your current recording.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _timer?.cancel();
              _waveformTimer?.cancel();
              setState(() {
                _recordingState = RecordingState.idle;
                _recordingDuration = Duration.zero;
                _transcribedText = '';
                _waveformData = [];
              });
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _transcribeAudio() async {
    setState(() {
      _isTranscribing = true;
    });

    // Simulate transcription delay
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isTranscribing = false;
      _transcribedText = 'This is a sample transcription of your voice recording. '
          'In the actual app, this would be the real transcribed text from your audio.';
    });
  }

  void _saveRecording() {
    // Return the recording data to the diary editor
    Navigator.pop(context, {
      'duration': _recordingDuration,
      'transcription': _transcribedText,
      // 'audioPath': would contain actual audio file path
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Voice recording saved'),
        backgroundColor: AppColors.success,
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  final List<double> waveformData;
  final Color color;
  final bool isDark;

  _WaveformPainter({
    required this.waveformData,
    required this.color,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (waveformData.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final centerY = size.height / 2;
    final barWidth = size.width / waveformData.length;
    final maxAmplitude = size.height / 3;

    for (var i = 0; i < waveformData.length; i++) {
      final x = i * barWidth + barWidth / 2;
      final amplitude = waveformData[i] * maxAmplitude;

      // Draw gradient bars
      final gradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withOpacity(0.8),
          color.withOpacity(0.4),
        ],
      );

      final rect = Rect.fromCenter(
        center: Offset(x, centerY),
        width: barWidth * 0.6,
        height: amplitude * 2,
      );

      final gradientPaint = Paint()
        ..shader = gradient.createShader(rect);

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        gradientPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) {
    return oldDelegate.waveformData != waveformData;
  }
}
