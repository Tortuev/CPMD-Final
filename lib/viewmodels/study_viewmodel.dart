import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/achievement.dart';
import '../models/focus_session.dart';
import '../models/study_note.dart';
import '../models/study_task.dart';
import '../repositories/study_repository.dart';

class StudyViewModel extends ChangeNotifier {
  StudyViewModel(this._repository);

  final StudyRepository _repository;
  final _uuid = const Uuid();

  bool _isBusy = false;
  String? _aiOutput;
  List<String> _quiz = [];
  DateTime _selectedDate = DateTime.now();

  bool get isBusy => _isBusy;
  String? get aiOutput => _aiOutput;
  List<String> get quiz => List.unmodifiable(_quiz);
  DateTime get selectedDate => _selectedDate;

  List<StudyTask> get tasks => _repository.tasks;
  List<StudyNote> get notes => _repository.notes;
  List<FocusSession> get sessions => _repository.sessions;

  List<StudyTask> get activeTasks =>
      tasks.where((task) => !task.isCompleted).toList();
  List<StudyTask> get completedTasks =>
      tasks.where((task) => task.isCompleted).toList();
  List<StudyTask> get urgentTasks =>
      activeTasks.where((task) => task.priority.weight >= 3).toList();

  double get dailyProgress {
    if (tasks.isEmpty) return 0;
    return completedTasks.length / tasks.length;
  }

  int get studyMinutesToday {
    final now = DateTime.now();
    return sessions
        .where(
          (session) =>
              session.startedAt.year == now.year &&
              session.startedAt.month == now.month &&
              session.startedAt.day == now.day,
        )
        .fold(0, (sum, session) => sum + session.minutes);
  }

  double get focusScore {
    final taskScore = dailyProgress * 50;
    final focusScore = min(studyMinutesToday / 120, 1) * 50;
    return taskScore + focusScore;
  }

  int get xp {
    return completedTasks.length * 40 +
        sessions.fold(0, (sum, item) => sum + item.minutes);
  }

  int get streak {
    final days = sessions
        .map(
          (session) => DateTime(
            session.startedAt.year,
            session.startedAt.month,
            session.startedAt.day,
          ),
        )
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));
    var streak = 0;
    var cursor = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    for (final day in days) {
      if (day == cursor) {
        streak++;
        cursor = cursor.subtract(const Duration(days: 1));
      }
    }
    return max(streak, sessions.isEmpty ? 0 : 1);
  }

  Map<String, int> get categoryDistribution {
    final result = <String, int>{};
    for (final task in tasks) {
      result[task.category] = (result[task.category] ?? 0) + 1;
    }
    return result;
  }

  List<int> get weeklyFocusMinutes {
    final now = DateTime.now();
    return List.generate(7, (index) {
      final day = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: 6 - index));
      return sessions
          .where(
            (session) =>
                session.startedAt.year == day.year &&
                session.startedAt.month == day.month &&
                session.startedAt.day == day.day,
          )
          .fold(0, (sum, session) => sum + session.minutes);
    });
  }

  List<int> get weeklyTaskCompletion {
    final now = DateTime.now();
    return List.generate(7, (index) {
      final day = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: 6 - index));
      return completedTasks.where((task) {
        final created = task.createdAt ?? DateTime.now();
        return created.year == day.year &&
            created.month == day.month &&
            created.day == day.day;
      }).length;
    });
  }

  List<Achievement> get achievements {
    return [
      Achievement(
        title: 'First Focus',
        description: 'Complete one Pomodoro session',
        icon: 'timer',
        unlocked: sessions.isNotEmpty,
      ),
      Achievement(
        title: 'Task Closer',
        description: 'Complete five tasks',
        icon: 'check',
        unlocked: completedTasks.length >= 5,
      ),
      Achievement(
        title: 'Streak Builder',
        description: 'Study three days in a row',
        icon: 'bolt',
        unlocked: streak >= 3,
      ),
      Achievement(
        title: 'AI Learner',
        description: 'Generate AI study content',
        icon: 'spark',
        unlocked: _aiOutput != null || _quiz.isNotEmpty,
      ),
    ];
  }

  Future<void> load() async {
    _setBusy(true);
    await _repository.load();
    _setBusy(false);
  }

  Future<void> addTask({
    required String title,
    required String description,
    required String category,
    required DateTime deadline,
    required TaskPriority priority,
    required int estimatedMinutes,
  }) async {
    final smartPriority = _repository.ai.recommendPriority(
      deadline: deadline,
      estimatedMinutes: estimatedMinutes,
      hasExamKeywords: title.toLowerCase().contains('exam') ||
          description.toLowerCase().contains('exam'),
    );
    final finalPriority = TaskPriority.values.firstWhere(
      (item) => item.label == smartPriority,
      orElse: () => priority,
    );

    await _repository.addTask(
      StudyTask(
        id: _uuid.v4(),
        title: title,
        description: description,
        category: category,
        deadline: deadline,
        priority:
            finalPriority.weight > priority.weight ? finalPriority : priority,
        estimatedMinutes: estimatedMinutes,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  Future<void> updateTask(StudyTask task) async {
    await _repository.updateTask(task);
    notifyListeners();
  }

  Future<void> toggleTask(StudyTask task) async {
    await _repository.updateTask(task.copyWith(isCompleted: !task.isCompleted));
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    await _repository.deleteTask(id);
    notifyListeners();
  }

  Future<void> reorderTasks(int oldIndex, int newIndex) async {
    await _repository.reorderTasks(oldIndex, newIndex);
    notifyListeners();
  }

  Future<void> addNote({
    required String title,
    required String content,
    List<String> tags = const [],
    String? imagePath,
  }) async {
    await _repository.addNote(
      StudyNote(
        id: _uuid.v4(),
        title: title,
        content: content,
        updatedAt: DateTime.now(),
        tags: tags,
        imagePath: imagePath,
      ),
    );
    notifyListeners();
  }

  Future<void> updateNote(StudyNote note) async {
    await _repository.updateNote(note.copyWith(updatedAt: DateTime.now()));
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    await _repository.deleteNote(id);
    notifyListeners();
  }

  Future<void> toggleFavorite(StudyNote note) async {
    await updateNote(note.copyWith(isFavorite: !note.isFavorite));
  }

  Future<void> completeFocusSession({
    required int minutes,
    required String category,
  }) async {
    await _repository.addFocusSession(
      FocusSession(
        id: _uuid.v4(),
        startedAt: DateTime.now(),
        minutes: minutes,
        category: category,
      ),
    );
    notifyListeners();
  }

  Future<void> generateSummary(String text) async {
    _setBusy(true);
    _aiOutput = await _repository.generateSummary(text);
    _quiz = [];
    _setBusy(false);
  }

  Future<void> generateQuiz(String text) async {
    _setBusy(true);
    _quiz = await _repository.generateQuiz(text);
    _aiOutput = 'Quiz generated from your study material.';
    _setBusy(false);
  }

  Future<void> explain(String topic) async {
    _setBusy(true);
    _aiOutput = await _repository.explain(topic);
    _quiz = [];
    _setBusy(false);
  }

  Future<void> generateStudyPlan() async {
    _setBusy(true);
    _aiOutput = await _repository.generateStudyPlan(
      activeTasks.map((task) => task.title).toList(),
    );
    _quiz = [];
    _setBusy(false);
  }

  void motivation() {
    _aiOutput = _repository.ai.motivation();
    _quiz = [];
    notifyListeners();
  }

  void selectDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  List<StudyTask> tasksForSelectedDate() {
    return tasks.where((task) {
      return task.deadline.year == _selectedDate.year &&
          task.deadline.month == _selectedDate.month &&
          task.deadline.day == _selectedDate.day;
    }).toList();
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}
