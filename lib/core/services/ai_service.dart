import 'dart:convert';

import 'package:http/http.dart' as http;

class AiService {
  AiService({this.openAiApiKey});

  final String? openAiApiKey;

  Future<String> generateSummary(String text) async {
    return _ask(
      instruction: 'Summarize this study material in concise bullet points.',
      text: text,
      fallback: _localSummary(text),
    );
  }

  Future<List<String>> generateQuiz(String text) async {
    final response = await _ask(
      instruction: 'Create five short quiz questions from this material.',
      text: text,
      fallback: _localQuiz(text).join('\n'),
    );
    return response
        .split('\n')
        .map((line) => line.replaceFirst(RegExp(r'^\d+[\).\s-]*'), '').trim())
        .where((line) => line.isNotEmpty)
        .take(5)
        .toList();
  }

  Future<String> explain(String topic) async {
    return _ask(
      instruction:
          'Explain this topic to a university student using an analogy and key terms.',
      text: topic,
      fallback:
          'Think of $topic as a system with inputs, rules, and outputs. First identify the core idea, then connect every detail back to that idea. A good answer should define the term, show one example, and explain why it matters.',
    );
  }

  Future<String> generateStudyPlan(List<String> tasks) async {
    final text = tasks.join(', ');
    return _ask(
      instruction: 'Create a focused one-day study plan from these tasks.',
      text: text,
      fallback:
          '1. Start with the hardest task for 45 minutes.\n2. Take a 10 minute break.\n3. Review notes and write three recall questions.\n4. Complete one medium task.\n5. Finish with a 15 minute summary and tomorrow plan.',
    );
  }

  String recommendPriority({
    required DateTime deadline,
    required int estimatedMinutes,
    required bool hasExamKeywords,
  }) {
    final hoursLeft = deadline.difference(DateTime.now()).inHours;
    if (hoursLeft <= 24 || hasExamKeywords) return 'Urgent';
    if (hoursLeft <= 72 || estimatedMinutes >= 90) return 'High';
    if (hoursLeft <= 168) return 'Medium';
    return 'Low';
  }

  String motivation() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Morning momentum is rare. Use it for one high-value study block.';
    }
    if (hour < 18) {
      return 'Pick one task, close the rest, and make the next 25 minutes count.';
    }
    return 'End the day with one clean win: revise, summarize, or plan tomorrow.';
  }

  Future<String> _ask({
    required String instruction,
    required String text,
    required String fallback,
  }) async {
    final key = openAiApiKey;
    if (key == null || key.isEmpty) return fallback;

    try {
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $key',
        },
        body: jsonEncode({
          'model': 'gpt-4o-mini',
          'messages': [
            {'role': 'system', 'content': instruction},
            {'role': 'user', 'content': text},
          ],
          'temperature': 0.4,
          'max_tokens': 450,
        }),
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final choices = decoded['choices'] as List<dynamic>? ?? const [];
        if (choices.isNotEmpty) {
          final message = choices.first['message'] as Map<String, dynamic>?;
          final content = message?['content'] as String?;
          if (content != null && content.trim().isNotEmpty) {
            return content.trim();
          }
        }
      }
    } catch (_) {
      return fallback;
    }
    return fallback;
  }

  String _localSummary(String text) {
    final sentences = text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((sentence) => sentence.trim())
        .where((sentence) => sentence.length > 20)
        .take(4)
        .toList();

    if (sentences.isEmpty) {
      return 'Summary: add more study material and AI StudyHub will extract the key ideas.';
    }

    return sentences.map((sentence) => '- $sentence').join('\n');
  }

  List<String> _localQuiz(String text) {
    final words = text
        .replaceAll(RegExp(r'[^A-Za-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((word) => word.length > 5)
        .take(5)
        .toList();

    if (words.isEmpty) {
      return const [
        'What is the main idea of this topic?',
        'Which example best explains the concept?',
        'Why is this material important?',
        'How would you apply this in practice?',
        'What mistake should students avoid?',
      ];
    }

    return List.generate(
      5,
      (index) =>
          'How does "${words[index % words.length]}" connect to the main topic?',
    );
  }
}
