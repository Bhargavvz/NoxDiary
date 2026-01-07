import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../diary/providers/ai_provider.dart';

/// AI Assistant Widget - Chat interface and AI-powered features
class AIAssistantWidget extends ConsumerStatefulWidget {
  final String? currentContent;
  final Function(String)? onSuggestionApplied;
  final Function(String)? onPromptSelected;

  const AIAssistantWidget({
    super.key,
    this.currentContent,
    this.onSuggestionApplied,
    this.onPromptSelected,
  });

  @override
  ConsumerState<AIAssistantWidget> createState() => _AIAssistantWidgetState();
}

class _AIAssistantWidgetState extends ConsumerState<AIAssistantWidget>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _chatController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _chatController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final aiState = ref.watch(aiProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          
          // Header with AI status
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary,
                        AppColors.secondary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Assistant',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        aiState.isEnabled ? 'Powered by Gemini' : 'AI features disabled',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Tab bar
          TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            indicatorColor: AppColors.primary,
            tabs: const [
              Tab(text: 'Chat'),
              Tab(text: 'Prompts'),
              Tab(text: 'Enhance'),
            ],
          ),
          
          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildChatTab(context, ref),
                _buildPromptsTab(context, ref),
                _buildEnhanceTab(context, ref),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatTab(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final chatHistory = ref.watch(chatHistoryProvider);
    final aiState = ref.watch(aiProvider);

    return Column(
      children: [
        Expanded(
          child: chatHistory.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 48,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Start a conversation',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ask for writing help, reflection questions,\nor anything about your diary',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: chatHistory.length,
                  itemBuilder: (context, index) {
                    final message = chatHistory[index];
                    return _ChatBubble(
                      message: message.content,
                      isUser: message.isUser,
                      timestamp: message.timestamp,
                    );
                  },
                ),
        ),
        
        // Loading indicator
        if (aiState.isProcessing)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 12),
                Text(
                  'AI is thinking...',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
        
        // Chat input
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            border: Border(
              top: BorderSide(
                color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
              ),
            ),
          ),
          child: SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    decoration: InputDecoration(
                      hintText: 'Ask the AI assistant...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(ref),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: () => _sendMessage(ref),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPromptsTab(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final prompts = ref.watch(reflectionPromptsProvider);

    final defaultPrompts = [
      'What made you smile today?',
      'What are you grateful for right now?',
      'What challenged you today and how did you handle it?',
      'Describe a moment that surprised you today.',
      'What would you tell your past self?',
      'What are you looking forward to tomorrow?',
      'How are you feeling in this moment?',
      'What did you learn today?',
      'Who made a positive impact on your day?',
      'What would make tomorrow even better?',
    ];

    final displayPrompts = prompts.isEmpty ? defaultPrompts : prompts;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: displayPrompts.length,
      itemBuilder: (context, index) {
        final prompt = displayPrompts[index];
        return _PromptCard(
          prompt: prompt,
          onTap: () {
            widget.onPromptSelected?.call(prompt);
            Navigator.pop(context);
          },
        );
      },
    );
  }

  Widget _buildEnhanceTab(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final aiState = ref.watch(aiProvider);

    final enhancementOptions = [
      _EnhancementOption(
        icon: Icons.auto_fix_high,
        title: 'Improve Writing',
        description: 'Enhance grammar, clarity, and flow',
        color: AppColors.primary,
        onTap: () async {
          if (widget.currentContent != null && widget.currentContent!.isNotEmpty) {
            final result = await ref.read(aiProvider.notifier).enhanceWriting(
              widget.currentContent!,
              style: 'fluent',
            );
            if (result != null) {
              widget.onSuggestionApplied?.call(result.enhancedText);
              if (mounted) Navigator.pop(context);
            }
          }
        },
      ),
      _EnhancementOption(
        icon: Icons.format_quote,
        title: 'Make More Expressive',
        description: 'Add emotional depth and vivid details',
        color: AppColors.secondary,
        onTap: () async {
          if (widget.currentContent != null && widget.currentContent!.isNotEmpty) {
            final result = await ref.read(aiProvider.notifier).enhanceWriting(
              widget.currentContent!,
              style: 'expressive',
            );
            if (result != null) {
              widget.onSuggestionApplied?.call(result.enhancedText);
              if (mounted) Navigator.pop(context);
            }
          }
        },
      ),
      _EnhancementOption(
        icon: Icons.short_text,
        title: 'Make Concise',
        description: 'Shorten while keeping key points',
        color: AppColors.moodGood,
        onTap: () async {
          if (widget.currentContent != null && widget.currentContent!.isNotEmpty) {
            final result = await ref.read(aiProvider.notifier).enhanceWriting(
              widget.currentContent!,
              style: 'concise',
            );
            if (result != null) {
              widget.onSuggestionApplied?.call(result.enhancedText);
              if (mounted) Navigator.pop(context);
            }
          }
        },
      ),
      _EnhancementOption(
        icon: Icons.psychology,
        title: 'Analyze Mood',
        description: 'Detect emotional tone in your writing',
        color: AppColors.moodAwesome,
        onTap: () async {
          if (widget.currentContent != null && widget.currentContent!.isNotEmpty) {
            final analysis = await ref.read(aiProvider.notifier).analyzeMood(
              widget.currentContent!,
            );
            if (analysis != null && mounted) {
              _showMoodAnalysisDialog(context, analysis);
            }
          }
        },
      ),
      _EnhancementOption(
        icon: Icons.summarize,
        title: 'Generate Summary',
        description: 'Create a brief summary of your entry',
        color: AppColors.info,
        onTap: () async {
          if (widget.currentContent != null && widget.currentContent!.isNotEmpty) {
            final summary = await ref.read(aiProvider.notifier).generateSummary(
              widget.currentContent!,
            );
            if (summary != null && mounted) {
              _showSummaryDialog(context, summary);
            }
          }
        },
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (widget.currentContent == null || widget.currentContent!.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.warning),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Write some content first to use AI enhancement features.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        ...enhancementOptions.map((option) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _EnhancementCard(
            option: option,
            isEnabled: widget.currentContent != null && widget.currentContent!.isNotEmpty,
            isLoading: aiState.isProcessing,
          ),
        )),
      ],
    );
  }

  void _sendMessage(WidgetRef ref) {
    final message = _chatController.text.trim();
    if (message.isEmpty) return;

    ref.read(aiProvider.notifier).sendMessage(message);
    _chatController.clear();

    // Scroll to bottom after message
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showMoodAnalysisDialog(BuildContext context, MoodAnalysis analysis) {
    final theme = Theme.of(context);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.psychology, color: AppColors.primary),
            const SizedBox(width: 8),
            const Text('Mood Analysis'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAnalysisRow('Primary Mood', analysis.primaryMood.toUpperCase()),
            const SizedBox(height: 8),
            _buildAnalysisRow('Confidence', '${(analysis.confidence * 100).round()}%'),
            const SizedBox(height: 8),
            _buildAnalysisRow('Intensity', '${(analysis.intensity * 100).round()}%'),
            if (analysis.secondaryEmotions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Secondary Emotions:',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: analysis.secondaryEmotions.map((e) => Chip(
                  label: Text(e, style: const TextStyle(fontSize: 12)),
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                )).toList(),
              ),
            ],
            if (analysis.suggestion != null) ...[
              const SizedBox(height: 12),
              Text(
                'Suggestion:',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                analysis.suggestion!,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        Text(value),
      ],
    );
  }

  void _showSummaryDialog(BuildContext context, String summary) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.summarize, color: AppColors.info),
            SizedBox(width: 8),
            Text('Summary'),
          ],
        ),
        content: Text(summary),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onSuggestionApplied?.call(summary);
            },
            child: const Text('Use This'),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final String message;
  final bool isUser;
  final DateTime timestamp;

  const _ChatBubble({
    required this.message,
    required this.isUser,
    required this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser
              ? AppColors.primary
              : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isUser ? Colors.white : null,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isUser 
                    ? Colors.white.withOpacity(0.7)
                    : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromptCard extends StatelessWidget {
  final String prompt;
  final VoidCallback onTap;

  const _PromptCard({
    required this.prompt,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppColors.dividerDark : AppColors.dividerLight,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.lightbulb_outline,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                prompt,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ],
        ),
      ),
    );
  }
}

class _EnhancementOption {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  _EnhancementOption({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });
}

class _EnhancementCard extends StatelessWidget {
  final _EnhancementOption option;
  final bool isEnabled;
  final bool isLoading;

  const _EnhancementCard({
    required this.option,
    required this.isEnabled,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final effectiveColor = isEnabled ? option.color : Colors.grey;

    return GestureDetector(
      onTap: isEnabled && !isLoading ? option.onTap : null,
      child: Opacity(
        opacity: isEnabled ? 1.0 : 0.5,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: effectiveColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: effectiveColor.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: effectiveColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: isLoading
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(effectiveColor),
                        ),
                      )
                    : Icon(option.icon, color: effectiveColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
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
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: effectiveColor.withOpacity(0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Floating AI button to show in editor
class AIFloatingButton extends StatelessWidget {
  final VoidCallback onTap;

  const AIFloatingButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.secondary],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(
          Icons.auto_awesome,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }
}
