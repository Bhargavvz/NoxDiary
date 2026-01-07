import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/services/ai_service.dart';
import '../../../domain/entities/mood.dart';

// AI Feature State
class AIState {
  final bool isEnabled;
  final bool isInitialized;
  final String? apiKey;
  final bool autoMoodDetection;
  final bool writingAssistant;
  final bool dailyPrompts;
  final List<String> reflectionPrompts;
  final List<ChatMessage> chatHistory;
  final bool isProcessing;
  final String? error;

  const AIState({
    this.isEnabled = false,
    this.isInitialized = false,
    this.apiKey,
    this.autoMoodDetection = true,
    this.writingAssistant = true,
    this.dailyPrompts = true,
    this.reflectionPrompts = const [],
    this.chatHistory = const [],
    this.isProcessing = false,
    this.error,
  });

  AIState copyWith({
    bool? isEnabled,
    bool? isInitialized,
    String? apiKey,
    bool? autoMoodDetection,
    bool? writingAssistant,
    bool? dailyPrompts,
    List<String>? reflectionPrompts,
    List<ChatMessage>? chatHistory,
    bool? isProcessing,
    String? error,
  }) {
    return AIState(
      isEnabled: isEnabled ?? this.isEnabled,
      isInitialized: isInitialized ?? this.isInitialized,
      apiKey: apiKey ?? this.apiKey,
      autoMoodDetection: autoMoodDetection ?? this.autoMoodDetection,
      writingAssistant: writingAssistant ?? this.writingAssistant,
      dailyPrompts: dailyPrompts ?? this.dailyPrompts,
      reflectionPrompts: reflectionPrompts ?? this.reflectionPrompts,
      chatHistory: chatHistory ?? this.chatHistory,
      isProcessing: isProcessing ?? this.isProcessing,
      error: error,
    );
  }
}

class ChatMessage {
  final String role; // 'user' or 'assistant'
  final String content;
  final DateTime timestamp;

  ChatMessage({
    required this.role,
    required this.content,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, String> toMap() => {'role': role, 'content': content};
}

// AI Notifier
class AINotifier extends StateNotifier<AIState> {
  final AIService _aiService = AIService.instance;
  late Box<String> _settingsBox;

  AINotifier() : super(const AIState()) {
    _init();
  }

  Future<void> _init() async {
    _settingsBox = await Hive.openBox<String>('ai_settings');
    await _loadSettings();
  }

  Future<void> _loadSettings() async {
    final apiKey = _settingsBox.get('api_key');
    final isEnabled = _settingsBox.get('is_enabled') == 'true';
    final autoMood = _settingsBox.get('auto_mood') != 'false';
    final assistant = _settingsBox.get('writing_assistant') != 'false';
    final prompts = _settingsBox.get('daily_prompts') != 'false';

    if (apiKey != null && apiKey.isNotEmpty) {
      await _aiService.initialize(apiKey);
    }

    state = state.copyWith(
      apiKey: apiKey,
      isEnabled: isEnabled && apiKey != null,
      isInitialized: _aiService.isInitialized,
      autoMoodDetection: autoMood,
      writingAssistant: assistant,
      dailyPrompts: prompts,
    );

    // Load default prompts
    if (state.dailyPrompts) {
      await refreshPrompts();
    }
  }

  Future<void> setApiKey(String apiKey) async {
    await _settingsBox.put('api_key', apiKey);
    await _aiService.initialize(apiKey);

    state = state.copyWith(
      apiKey: apiKey,
      isInitialized: _aiService.isInitialized,
      isEnabled: _aiService.isInitialized,
      error: null,
    );

    await _settingsBox.put('is_enabled', 'true');
  }

  Future<void> removeApiKey() async {
    await _settingsBox.delete('api_key');
    await _settingsBox.put('is_enabled', 'false');

    state = state.copyWith(
      apiKey: null,
      isEnabled: false,
      isInitialized: false,
    );
  }

  Future<void> toggleAI(bool enabled) async {
    await _settingsBox.put('is_enabled', enabled.toString());
    state = state.copyWith(isEnabled: enabled && state.isInitialized);
  }

  Future<void> toggleAutoMoodDetection(bool enabled) async {
    await _settingsBox.put('auto_mood', enabled.toString());
    state = state.copyWith(autoMoodDetection: enabled);
  }

  Future<void> toggleWritingAssistant(bool enabled) async {
    await _settingsBox.put('writing_assistant', enabled.toString());
    state = state.copyWith(writingAssistant: enabled);
  }

  Future<void> toggleDailyPrompts(bool enabled) async {
    await _settingsBox.put('daily_prompts', enabled.toString());
    state = state.copyWith(dailyPrompts: enabled);
  }

  // AI Operations
  Future<MoodAnalysis?> analyzeMood(String text) async {
    if (!state.isEnabled || !state.autoMoodDetection) return null;

    state = state.copyWith(isProcessing: true, error: null);

    try {
      final analysis = await _aiService.analyzeMood(text);
      state = state.copyWith(isProcessing: false);
      return analysis;
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: 'Failed to analyze mood: $e',
      );
      return null;
    }
  }

  Future<WritingEnhancement?> enhanceWriting(String text) async {
    if (!state.isEnabled || !state.writingAssistant) return null;

    state = state.copyWith(isProcessing: true, error: null);

    try {
      final enhancement = await _aiService.enhanceWriting(text);
      state = state.copyWith(isProcessing: false);
      return enhancement;
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: 'Failed to enhance writing: $e',
      );
      return null;
    }
  }

  Future<String?> generateSummary(String text) async {
    if (!state.isEnabled) return null;

    state = state.copyWith(isProcessing: true, error: null);

    try {
      final summary = await _aiService.generateSummary(text);
      state = state.copyWith(isProcessing: false);
      return summary;
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: 'Failed to generate summary: $e',
      );
      return null;
    }
  }

  Future<void> refreshPrompts({String? recentContent, String? currentMood}) async {
    if (!state.dailyPrompts) return;

    try {
      final prompts = await _aiService.generateReflectionPrompts(
        recentContent: recentContent,
        currentMood: currentMood,
      );
      state = state.copyWith(reflectionPrompts: prompts);
    } catch (e) {
      // Use default prompts on failure
      state = state.copyWith(reflectionPrompts: [
        "What moment today made you feel most alive?",
        "What are you grateful for right now?",
        "What's one thing you'd like to let go of?",
        "How did you take care of yourself today?",
        "What's something you're looking forward to?",
      ]);
    }
  }

  Future<WeeklyInsights?> getWeeklyInsights({
    required List<Map<String, dynamic>> entries,
    required Map<int, int> moodDistribution,
  }) async {
    if (!state.isEnabled) return null;

    state = state.copyWith(isProcessing: true, error: null);

    try {
      final insights = await _aiService.generateWeeklyInsights(
        entries: entries,
        moodDistribution: moodDistribution,
      );
      state = state.copyWith(isProcessing: false);
      return insights;
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: 'Failed to generate insights: $e',
      );
      return null;
    }
  }

  Future<YearlySummary?> getYearlySummary({
    required int year,
    required int totalEntries,
    required int totalWords,
    required Map<int, int> monthlyMoods,
    required List<String> topTags,
    required int longestStreak,
  }) async {
    if (!state.isEnabled) return null;

    state = state.copyWith(isProcessing: true, error: null);

    try {
      final summary = await _aiService.generateYearlySummary(
        year: year,
        totalEntries: totalEntries,
        totalWords: totalWords,
        monthlyMoods: monthlyMoods,
        topTags: topTags,
        longestStreak: longestStreak,
      );
      state = state.copyWith(isProcessing: false);
      return summary;
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: 'Failed to generate yearly summary: $e',
      );
      return null;
    }
  }

  // Chat functionality
  Future<void> sendMessage(String message) async {
    if (!state.isEnabled) return;

    final userMessage = ChatMessage(role: 'user', content: message);
    final updatedHistory = [...state.chatHistory, userMessage];
    state = state.copyWith(
      chatHistory: updatedHistory,
      isProcessing: true,
      error: null,
    );

    try {
      final historyMaps = state.chatHistory.map((m) => m.toMap()).toList();
      final response = await _aiService.chat(message, history: historyMaps);

      final assistantMessage = ChatMessage(role: 'assistant', content: response);
      state = state.copyWith(
        chatHistory: [...updatedHistory, assistantMessage],
        isProcessing: false,
      );
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: 'Failed to get response: $e',
      );
    }
  }

  void clearChatHistory() {
    state = state.copyWith(chatHistory: []);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Providers
final aiProvider = StateNotifierProvider<AINotifier, AIState>((ref) {
  return AINotifier();
});

// Derived providers
final aiEnabledProvider = Provider<bool>((ref) {
  return ref.watch(aiProvider).isEnabled;
});

final aiProcessingProvider = Provider<bool>((ref) {
  return ref.watch(aiProvider).isProcessing;
});

final reflectionPromptsProvider = Provider<List<String>>((ref) {
  return ref.watch(aiProvider).reflectionPrompts;
});

final chatHistoryProvider = Provider<List<ChatMessage>>((ref) {
  return ref.watch(aiProvider).chatHistory;
});

final aiErrorProvider = Provider<String?>((ref) {
  return ref.watch(aiProvider).error;
});
