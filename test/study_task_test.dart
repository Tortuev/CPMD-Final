import 'package:ai_studyhub/models/study_task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('task serialization keeps priority and deadline', () {
    final deadline = DateTime(2026, 5, 20, 10);
    final task = StudyTask(
      id: '1',
      title: 'Prepare exam',
      description: 'Review notes',
      category: 'Exams',
      deadline: deadline,
      priority: TaskPriority.high,
      estimatedMinutes: 90,
    );

    final restored = StudyTask.fromMap(task.toMap());

    expect(restored.title, 'Prepare exam');
    expect(restored.priority, TaskPriority.high);
    expect(restored.deadline, deadline);
  });
}
