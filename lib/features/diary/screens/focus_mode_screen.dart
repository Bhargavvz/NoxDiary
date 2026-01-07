import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';

/// Focus Mode / Zen Writing Screen
/// A distraction-free writing experience with minimal UI
class FocusModeScreen extends ConsumerStatefulWidget {
  final String? initialContent;
  final String? initialTitle;

  const FocusModeScreen({
    super.key,
    this.initialContent,
    this.initialTitle,
  });

  @override
  ConsumerState<FocusModeScreen> createState() => _FocusModeScreenState();
}

class _FocusModeScreenState extends ConsumerState<FocusModeScreen>
    with SingleTickerProviderStateMixin {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late FocusNode _contentFocusNode;
  late AnimationController _fadeController;
  
  bool _showUI = true;
  bool _hasChanges = false;
  int _wordCount = 0;
  int _characterCount = 0;
  DateTime? _sessionStart;
  Duration _writingTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _contentController = TextEditingController(text: widget.initialContent ?? '');
    _contentFocusNode = FocusNode();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      value: 1.0,
    );

    _contentController.addListener(_onContentChanged);
    _updateStats();
    _sessionStart = DateTime.now();

    // Hide status bar for immersive experience
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
      overlays: [],
    );
  }

  @override
  void dispose() {
    // Restore system UI
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    
    _titleController.dispose();
    _contentController.dispose();
    _contentFocusNode.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _onContentChanged() {
    _updateStats();
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  void _updateStats() {
    final text = _contentController.text;
    setState(() {
      _characterCount = text.length;
      _wordCount = text.isEmpty 
          ? 0 
          : text.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).length;
    });
  }

  void _toggleUI() {
    setState(() => _showUI = !_showUI);
    if (_showUI) {
      _fadeController.forward();
    } else {
      _fadeController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Calculate writing session time
    if (_sessionStart != null) {
      _writingTime = DateTime.now().difference(_sessionStart!);
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _toggleUI,
        child: Stack(
          children: [
            // Background gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0D0D0D),
                    Color(0xFF1A1A1A),
                    Color(0xFF0D0D0D),
                  ],
                ),
              ),
            ),

            // Main content
            SafeArea(
              child: Column(
                children: [
                  // Top bar (fades)
                  FadeTransition(
                    opacity: _fadeController,
                    child: _buildTopBar(context),
                  ),

                  // Writing area
                  Expanded(
                    child: _buildWritingArea(context),
                  ),

                  // Bottom stats (fades)
                  FadeTransition(
                    opacity: _fadeController,
                    child: _buildBottomStats(context),
                  ),
                ],
              ),
            ),

            // Subtle breathing indicator
            if (!_showUI)
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: _buildBreathingIndicator(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white54),
            onPressed: () => _showExitDialog(),
          ),
          const Spacer(),
          if (_hasChanges)
            TextButton.icon(
              icon: const Icon(Icons.check, color: AppColors.primary),
              label: const Text(
                'Done',
                style: TextStyle(color: AppColors.primary),
              ),
              onPressed: _saveAndExit,
            ),
        ],
      ),
    );
  }

  Widget _buildWritingArea(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          
          // Title field
          TextField(
            controller: _titleController,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w300,
              letterSpacing: 0.5,
            ),
            decoration: const InputDecoration(
              hintText: 'Title',
              hintStyle: TextStyle(
                color: Colors.white24,
                fontSize: 28,
                fontWeight: FontWeight.w300,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            maxLines: 1,
            textCapitalization: TextCapitalization.sentences,
          ),

          const SizedBox(height: 24),

          // Content field
          TextField(
            controller: _contentController,
            focusNode: _contentFocusNode,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 18,
              height: 1.8,
              letterSpacing: 0.3,
            ),
            decoration: const InputDecoration(
              hintText: 'Start writing...\n\nLet your thoughts flow freely in this distraction-free space.',
              hintStyle: TextStyle(
                color: Colors.white12,
                fontSize: 18,
                height: 1.8,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            maxLines: null,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
          ),

          const SizedBox(height: 200), // Extra scroll space
        ],
      ),
    );
  }

  Widget _buildBottomStats(BuildContext context) {
    final minutes = _writingTime.inMinutes;
    final timeText = minutes > 0 ? '$minutes min' : '< 1 min';

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildStatChip(Icons.text_fields, '$_wordCount words'),
          const SizedBox(width: 24),
          _buildStatChip(Icons.schedule, timeText),
        ],
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white30),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white30,
            fontSize: 12,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildBreathingIndicator() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.3, end: 0.6),
      duration: const Duration(seconds: 4),
      builder: (context, value, child) {
        return Center(
          child: Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(value),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
      onEnd: () {
        // Restart animation
        setState(() {});
      },
    );
  }

  void _showExitDialog() {
    if (!_hasChanges) {
      Navigator.pop(context);
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text(
          'Leave Focus Mode?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'You have unsaved changes. What would you like to do?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(this.context); // Exit focus mode
            },
            child: const Text(
              'Discard',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _saveAndExit();
            },
            child: const Text(
              'Save & Exit',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  void _saveAndExit() {
    Navigator.pop(context, {
      'title': _titleController.text,
      'content': _contentController.text,
      'wordCount': _wordCount,
      'writingTime': _writingTime,
    });
  }
}

/// Prompt card for reflection prompts in focus mode
class ReflectionPromptCard extends StatelessWidget {
  final String prompt;
  final VoidCallback? onTap;

  const ReflectionPromptCard({
    super.key,
    required this.prompt,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.lightbulb_outline,
              color: AppColors.primary,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                prompt,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white24,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
