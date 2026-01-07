import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../domain/entities/mood.dart';

/// AI Service using Google Gemini API
/// Provides mood detection, writing assistance, summaries, and insights
class AIService {
  AIService._();
  static final AIService instance = AIService._();

  String? _apiKey;
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  static const String _model = 'gemini-1.5-flash';

  /// Initialize the AI service with API key
  Future<void> initialize(String apiKey) async {
    _apiKey = apiKey;
  }

  /// Check if service is initialized
  bool get isInitialized => _apiKey != null && _apiKey!.isNotEmpty;

  /// Analyze text sentiment and detect mood
  Future<MoodAnalysis> analyzeMood(String text) async {
    if (!isInitialized) {
      return _fallbackMoodAnalysis(text);
    }

    try {
      final prompt = '''
Analyze the emotional tone and mood of the following diary entry text. 
Return a JSON object with:
- "moodLevel": number from 1-5 (1=terrible, 2=bad, 3=neutral, 4=good, 5=awesome)
- "confidence": number from 0-1 indicating confidence in the analysis
- "dominantEmotions": array of top 3 emotions detected (e.g., ["happy", "grateful", "hopeful"])
- "summary": brief 1-sentence emotional summary

Text to analyze:
"""
$text
"""

Respond ONLY with valid JSON, no markdown or explanation.
''';

      final response = await _callGemini(prompt);
      final json = jsonDecode(response) as Map<String, dynamic>;

      return MoodAnalysis(
        moodLevel: (json['moodLevel'] as num).toInt(),
        confidence: (json['confidence'] as num).toDouble(),
        dominantEmotions: List<String>.from(json['dominantEmotions'] ?? []),
        summary: json['summary'] as String? ?? '',
      );
    } catch (e) {
      debugPrint('AI mood analysis failed: $e');
      return _fallbackMoodAnalysis(text);
    }
  }

  /// Enhance writing with grammar and style improvements
  Future<WritingEnhancement> enhanceWriting(String text) async {
    if (!isInitialized) {
      return WritingEnhancement(
        enhancedText: text,
        suggestions: [],
        grammarIssues: [],
      );
    }

    try {
      final prompt = '''
Improve the following diary entry text while preserving the author's voice and personal style.
Return a JSON object with:
- "enhancedText": the improved text with better grammar and flow
- "suggestions": array of specific improvement suggestions made
- "grammarIssues": array of grammar issues found and fixed

Original text:
"""
$text
"""

Respond ONLY with valid JSON, no markdown or explanation.
''';

      final response = await _callGemini(prompt);
      final json = jsonDecode(response) as Map<String, dynamic>;

      return WritingEnhancement(
        enhancedText: json['enhancedText'] as String? ?? text,
        suggestions: List<String>.from(json['suggestions'] ?? []),
        grammarIssues: List<String>.from(json['grammarIssues'] ?? []),
      );
    } catch (e) {
      debugPrint('AI writing enhancement failed: $e');
      return WritingEnhancement(
        enhancedText: text,
        suggestions: [],
        grammarIssues: [],
      );
    }
  }

  /// Generate a summary of diary entry
  Future<String> generateSummary(String text, {int maxWords = 50}) async {
    if (!isInitialized || text.isEmpty) {
      return _generateLocalSummary(text, maxWords);
    }

    try {
      final prompt = '''
Summarize the following diary entry in approximately $maxWords words. 
Capture the key events, emotions, and themes.
Return ONLY the summary text, no quotes or explanation.

Diary entry:
"""
$text
"""
''';

      return await _callGemini(prompt);
    } catch (e) {
      debugPrint('AI summary failed: $e');
      return _generateLocalSummary(text, maxWords);
    }
  }

  /// Generate daily reflection prompts based on recent entries
  Future<List<String>> generateReflectionPrompts({
    String? recentContent,
    String? currentMood,
  }) async {
    if (!isInitialized) {
      return _defaultReflectionPrompts;
    }

    try {
      final context = recentContent != null
          ? 'Recent diary content: "$recentContent"'
          : 'No recent entries available.';
      final mood = currentMood != null ? 'Current mood: $currentMood' : '';

      final prompt = '''
Generate 5 thoughtful, personalized diary reflection prompts for journaling.
$context
$mood

The prompts should:
1. Encourage self-reflection and emotional exploration
2. Be open-ended but specific enough to inspire writing
3. Vary in theme (gratitude, goals, emotions, experiences, growth)

Return a JSON array of 5 prompt strings.
Respond ONLY with valid JSON array, no markdown or explanation.
''';

      final response = await _callGemini(prompt);
      final prompts = List<String>.from(jsonDecode(response));
      return prompts.isNotEmpty ? prompts : _defaultReflectionPrompts;
    } catch (e) {
      debugPrint('AI prompts failed: $e');
      return _defaultReflectionPrompts;
    }
  }

  /// Generate weekly emotional insights
  Future<WeeklyInsights> generateWeeklyInsights({
    required List<Map<String, dynamic>> entries,
    required Map<int, int> moodDistribution,
  }) async {
    if (!isInitialized || entries.isEmpty) {
      return WeeklyInsights(
        summary: 'Keep journaling to unlock AI-powered insights!',
        highlights: [],
        emotionalTrend: 'neutral',
        suggestions: ['Write daily to build your reflection habit'],
      );
    }

    try {
      final entrySummaries = entries.take(7).map((e) {
        return '- ${e['date']}: Mood ${e['mood']}, "${e['preview']}"';
      }).join('\n');

      final prompt = '''
Analyze this week's diary entries and provide insights:

Entries:
$entrySummaries

Mood distribution: $moodDistribution

Return a JSON object with:
- "summary": 2-3 sentence overview of the emotional week
- "highlights": array of 3 key moments or themes noticed
- "emotionalTrend": one of "improving", "stable", "declining", "variable"
- "suggestions": array of 2-3 wellness or journaling suggestions

Respond ONLY with valid JSON, no markdown or explanation.
''';

      final response = await _callGemini(prompt);
      final json = jsonDecode(response) as Map<String, dynamic>;

      return WeeklyInsights(
        summary: json['summary'] as String? ?? '',
        highlights: List<String>.from(json['highlights'] ?? []),
        emotionalTrend: json['emotionalTrend'] as String? ?? 'stable',
        suggestions: List<String>.from(json['suggestions'] ?? []),
      );
    } catch (e) {
      debugPrint('AI weekly insights failed: $e');
      return WeeklyInsights(
        summary: 'Unable to generate insights at this time.',
        highlights: [],
        emotionalTrend: 'stable',
        suggestions: [],
      );
    }
  }

  /// Generate yearly life summary
  Future<YearlySummary> generateYearlySummary({
    required int year,
    required int totalEntries,
    required int totalWords,
    required Map<int, int> monthlyMoods,
    required List<String> topTags,
    required int longestStreak,
  }) async {
    if (!isInitialized) {
      return YearlySummary(
        title: 'Your $year in Review',
        overview: 'You wrote $totalEntries entries with $totalWords words this year!',
        monthlyHighlights: {},
        achievements: ['Journaling Champion: $totalEntries entries'],
        growthAreas: [],
        memorableQuote: 'Every day is a new page in your story.',
      );
    }

    try {
      final prompt = '''
Generate an inspiring yearly diary summary for $year:

Stats:
- Total entries: $totalEntries
- Total words: $totalWords
- Longest streak: $longestStreak days
- Top tags/themes: ${topTags.join(', ')}
- Monthly average moods: $monthlyMoods

Return a JSON object with:
- "title": creative title for the year review
- "overview": 2-3 sentence inspiring overview of the year
- "monthlyHighlights": object with month numbers as keys and highlight strings as values (include at least 3-4 months)
- "achievements": array of 3-5 personal achievements to celebrate
- "growthAreas": array of 2-3 areas of growth noticed
- "memorableQuote": an inspiring quote or reflection for the year

Respond ONLY with valid JSON, no markdown or explanation.
''';

      final response = await _callGemini(prompt);
      final json = jsonDecode(response) as Map<String, dynamic>;

      final monthlyHighlights = <int, String>{};
      (json['monthlyHighlights'] as Map<String, dynamic>?)?.forEach((k, v) {
        monthlyHighlights[int.parse(k)] = v as String;
      });

      return YearlySummary(
        title: json['title'] as String? ?? 'Your $year in Review',
        overview: json['overview'] as String? ?? '',
        monthlyHighlights: monthlyHighlights,
        achievements: List<String>.from(json['achievements'] ?? []),
        growthAreas: List<String>.from(json['growthAreas'] ?? []),
        memorableQuote: json['memorableQuote'] as String? ?? '',
      );
    } catch (e) {
      debugPrint('AI yearly summary failed: $e');
      return YearlySummary(
        title: 'Your $year in Review',
        overview: 'You wrote $totalEntries entries this year!',
        monthlyHighlights: {},
        achievements: [],
        growthAreas: [],
        memorableQuote: '',
      );
    }
  }

  /// Chat with AI assistant for guided reflection
  Future<String> chat(String userMessage, {List<Map<String, String>>? history}) async {
    if (!isInitialized) {
      return _fallbackChatResponse(userMessage);
    }

    try {
      final historyContext = history != null
          ? history.map((m) => '${m['role']}: ${m['content']}').join('\n')
          : '';

      final prompt = '''
You are a compassionate, supportive AI journal companion named Nova. 
Your role is to help users reflect on their thoughts and emotions.
Be warm, empathetic, and encourage self-reflection without being preachy.
Keep responses concise (2-4 sentences) and end with a thoughtful question when appropriate.

${historyContext.isNotEmpty ? 'Conversation history:\n$historyContext\n' : ''}
User: $userMessage

Respond naturally and helpfully.
''';

      return await _callGemini(prompt);
    } catch (e) {
      debugPrint('AI chat failed: $e');
      return _fallbackChatResponse(userMessage);
    }
  }

  /// Call Gemini API
  Future<String> _callGemini(String prompt) async {
    final url = Uri.parse('$_baseUrl/models/$_model:generateContent?key=$_apiKey');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.7,
          'maxOutputTokens': 1024,
        },
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = data['candidates'] as List?;
      if (candidates != null && candidates.isNotEmpty) {
        final content = candidates[0]['content'] as Map<String, dynamic>?;
        final parts = content?['parts'] as List?;
        if (parts != null && parts.isNotEmpty) {
          var text = parts[0]['text'] as String;
          // Clean up response - remove markdown code blocks if present
          text = text.replaceAll(RegExp(r'^```json\s*'), '');
          text = text.replaceAll(RegExp(r'^```\s*'), '');
          text = text.replaceAll(RegExp(r'\s*```$'), '');
          return text.trim();
        }
      }
    }

    throw Exception('Failed to get AI response: ${response.statusCode}');
  }

  // Fallback methods when AI is not available
  MoodAnalysis _fallbackMoodAnalysis(String text) {
    // Simple keyword-based mood detection
    final lowerText = text.toLowerCase();
    int moodLevel = 3; // Default neutral

    final positiveWords = ['happy', 'great', 'amazing', 'wonderful', 'excited', 'grateful', 'love', 'joy', 'blessed', 'fantastic'];
    final negativeWords = ['sad', 'angry', 'frustrated', 'terrible', 'awful', 'depressed', 'anxious', 'worried', 'stressed', 'upset'];

    int positiveCount = 0;
    int negativeCount = 0;

    for (final word in positiveWords) {
      if (lowerText.contains(word)) positiveCount++;
    }
    for (final word in negativeWords) {
      if (lowerText.contains(word)) negativeCount++;
    }

    if (positiveCount > negativeCount + 2) {
      moodLevel = 5;
    } else if (positiveCount > negativeCount) {
      moodLevel = 4;
    } else if (negativeCount > positiveCount + 2) {
      moodLevel = 1;
    } else if (negativeCount > positiveCount) {
      moodLevel = 2;
    }

    return MoodAnalysis(
      moodLevel: moodLevel,
      confidence: 0.5,
      dominantEmotions: [],
      summary: 'Mood detected from keywords',
    );
  }

  String _generateLocalSummary(String text, int maxWords) {
    if (text.isEmpty) return '';
    final words = text.split(RegExp(r'\s+'));
    if (words.length <= maxWords) return text;
    return '${words.take(maxWords).join(' ')}...';
  }

  String _fallbackChatResponse(String userMessage) {
    final responses = [
      "That's a thoughtful reflection. What feelings come up when you think about this?",
      "Thank you for sharing. How has this been affecting you lately?",
      "I hear you. What do you think might help you process these thoughts?",
      "That sounds meaningful. Would you like to explore this further in your journal?",
      "Your feelings are valid. What would you like to focus on today?",
    ];
    return responses[userMessage.length % responses.length];
  }

  List<String> get _defaultReflectionPrompts => [
    "What moment today made you feel most alive?",
    "What are you grateful for right now?",
    "What's one thing you'd like to let go of?",
    "How did you take care of yourself today?",
    "What's something you're looking forward to?",
  ];
}

// Data models for AI responses
class MoodAnalysis {
  final int moodLevel;
  final double confidence;
  final List<String> dominantEmotions;
  final String summary;

  MoodAnalysis({
    required this.moodLevel,
    required this.confidence,
    required this.dominantEmotions,
    required this.summary,
  });

  Mood toMood() => Mood.fromLevel(moodLevel);
}

class WritingEnhancement {
  final String enhancedText;
  final List<String> suggestions;
  final List<String> grammarIssues;

  WritingEnhancement({
    required this.enhancedText,
    required this.suggestions,
    required this.grammarIssues,
  });

  bool get hasImprovements => 
      suggestions.isNotEmpty || grammarIssues.isNotEmpty;
}

class WeeklyInsights {
  final String summary;
  final List<String> highlights;
  final String emotionalTrend;
  final List<String> suggestions;

  WeeklyInsights({
    required this.summary,
    required this.highlights,
    required this.emotionalTrend,
    required this.suggestions,
  });
}

class YearlySummary {
  final String title;
  final String overview;
  final Map<int, String> monthlyHighlights;
  final List<String> achievements;
  final List<String> growthAreas;
  final String memorableQuote;

  YearlySummary({
    required this.title,
    required this.overview,
    required this.monthlyHighlights,
    required this.achievements,
    required this.growthAreas,
    required this.memorableQuote,
  });
}
