import 'package:ai_studyhub/core/services/ai_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('local AI summary creates bullet points without API key', () async {
    final service = AiService();
    final summary = await service.generateSummary(
      'Flutter is a UI toolkit. It uses widgets to build interfaces. Provider can manage state.',
    );

    expect(summary, contains('-'));
    expect(summary, contains('Flutter'));
  });

  test('priority recommendation reacts to urgent deadlines', () {
    final service = AiService();
    final result = service.recommendPriority(
      deadline: DateTime.now().add(const Duration(hours: 4)),
      estimatedMinutes: 40,
      hasExamKeywords: false,
    );

    expect(result, 'Urgent');
  });
}
