import 'package:uuid/uuid.dart';

import '../core/services/ai_service.dart';
import '../core/services/firebase_service.dart';
import '../core/services/local_cache_service.dart';
import '../models/focus_session.dart';
import '../models/study_note.dart';
import '../models/study_task.dart';

class StudyRepository {
  StudyRepository({
    required LocalCacheService cacheService,
    required AppFirebaseService firebaseService,
    required AiService aiService,
  })  : _cacheService = cacheService,
        _firebaseService = firebaseService,
        _aiService = aiService;

  final LocalCacheService _cacheService;
  final AppFirebaseService _firebaseService;
  final AiService _aiService;
  final _uuid = const Uuid();

  List<StudyTask> _tasks = [];
  List<StudyNote> _notes = [];
  List<FocusSession> _sessions = [];

  List<StudyTask> get tasks => List.unmodifiable(_tasks);
  List<StudyNote> get notes => List.unmodifiable(_notes);
  List<FocusSession> get sessions => List.unmodifiable(_sessions);
  AiService get ai => _aiService;

  Future<void> load() async {
    final taskMaps = _cacheService.readList('tasks');
    final noteMaps = _cacheService.readList('notes');
    final sessionMaps = _cacheService.readList('focus_sessions');

    _tasks = taskMaps.isEmpty
        ? _seedTasks()
        : taskMaps.map(StudyTask.fromMap).toList();
    _notes = noteMaps.isEmpty
        ? _seedNotes()
        : noteMaps.map(StudyNote.fromMap).toList();
    _sessions = sessionMaps.isEmpty
        ? _seedSessions()
        : sessionMaps.map(FocusSession.fromMap).toList();

    await _persist();
  }

  Future<void> addTask(StudyTask task) async {
    _tasks = [
      task.copyWith(id: task.id.isEmpty ? _uuid.v4() : task.id),
      ..._tasks,
    ];
    await _persist();
    await _syncTask(_tasks.first);
  }

  Future<void> updateTask(StudyTask task) async {
    _tasks = _tasks.map((item) => item.id == task.id ? task : item).toList();
    await _persist();
    await _syncTask(task);
  }

  Future<void> deleteTask(String id) async {
    _tasks = _tasks.where((task) => task.id != id).toList();
    await _persist();
  }

  Future<void> reorderTasks(int oldIndex, int newIndex) async {
    final copy = [..._tasks];
    if (newIndex > oldIndex) newIndex -= 1;
    final item = copy.removeAt(oldIndex);
    copy.insert(newIndex, item);
    _tasks = copy;
    await _persist();
  }

  Future<void> addNote(StudyNote note) async {
    _notes = [
      note.copyWith(id: note.id.isEmpty ? _uuid.v4() : note.id),
      ..._notes,
    ];
    await _persist();
    await _syncNote(_notes.first);
  }

  Future<void> updateNote(StudyNote note) async {
    _notes = _notes.map((item) => item.id == note.id ? note : item).toList();
    await _persist();
    await _syncNote(note);
  }

  Future<void> deleteNote(String id) async {
    _notes = _notes.where((note) => note.id != id).toList();
    await _persist();
  }

  Future<void> addFocusSession(FocusSession session) async {
    _sessions = [
      session.copyWithId(session.id.isEmpty ? _uuid.v4() : session.id),
      ..._sessions,
    ];
    await _persist();
  }

  Future<String> generateSummary(String text) =>
      _aiService.generateSummary(text);
  Future<List<String>> generateQuiz(String text) =>
      _aiService.generateQuiz(text);
  Future<String> explain(String topic) => _aiService.explain(topic);
  Future<String> generateStudyPlan(List<String> tasks) =>
      _aiService.generateStudyPlan(tasks);

  Future<void> _persist() async {
    await _cacheService.saveList(
      'tasks',
      _tasks.map((task) => task.toMap()).toList(),
    );
    await _cacheService.saveList(
      'notes',
      _notes.map((note) => note.toMap()).toList(),
    );
    await _cacheService.saveList(
      'focus_sessions',
      _sessions.map((session) => session.toMap()).toList(),
    );
  }

  Future<void> _syncTask(StudyTask task) async {
    await _firebaseService.syncDocument(
      collection: 'tasks',
      id: task.id,
      data: task.toMap(),
    );
  }

  Future<void> _syncNote(StudyNote note) async {
    await _firebaseService.syncDocument(
      collection: 'notes',
      id: note.id,
      data: note.toMap(),
    );
  }

  List<StudyTask> _seedTasks() {
    final now = DateTime.now();
    return [
      StudyTask(
        id: _uuid.v4(),
        title: 'Prepare Flutter final defense',
        description:
            'Review MVVM, Provider, Firebase sync, offline cache, and testing strategy.',
        category: 'Programming',
        deadline: now.add(const Duration(hours: 8)),
        priority: TaskPriority.urgent,
        estimatedMinutes: 120,
      ),
      StudyTask(
        id: _uuid.v4(),
        title: 'Summarize AI lecture notes',
        description: 'Create bullet summary and five quiz questions.',
        category: 'Research',
        deadline: now.add(const Duration(days: 1, hours: 3)),
        priority: TaskPriority.high,
        estimatedMinutes: 60,
      ),
      StudyTask(
        id: _uuid.v4(),
        title: 'Practice English presentation',
        description: 'Record a 5 minute explanation of app architecture.',
        category: 'English',
        deadline: now.add(const Duration(days: 2)),
        priority: TaskPriority.medium,
        estimatedMinutes: 45,
      ),
      StudyTask(
        id: _uuid.v4(),
        title: 'Complete math problem set',
        description: 'Finish chapter exercises and mark difficult formulas.',
        category: 'Math',
        deadline: now.add(const Duration(days: 4)),
        priority: TaskPriority.medium,
        estimatedMinutes: 90,
      ),
    ];
  }

  List<StudyNote> _seedNotes() {
    return [
      StudyNote(
        id: _uuid.v4(),
        title: 'MVVM Defense Notes',
        content:
            '## MVVM\nViews stay simple. ViewModels expose state and commands. Repositories handle local cache, Firebase, and AI services.',
        updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
        tags: const ['architecture', 'flutter'],
        isFavorite: true,
      ),
      StudyNote(
        id: _uuid.v4(),
        title: 'AI Prompt Ideas',
        content:
            '- Generate summaries\n- Convert notes into quizzes\n- Recommend task priorities\n- Build daily study plans',
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        tags: const ['ai', 'productivity'],
      ),
    ];
  }

  List<FocusSession> _seedSessions() {
    final now = DateTime.now();
    return [
      FocusSession(
        id: _uuid.v4(),
        startedAt: now.subtract(const Duration(hours: 3)),
        minutes: 25,
        category: 'Programming',
      ),
      FocusSession(
        id: _uuid.v4(),
        startedAt: now.subtract(const Duration(days: 1)),
        minutes: 50,
        category: 'Math',
      ),
      FocusSession(
        id: _uuid.v4(),
        startedAt: now.subtract(const Duration(days: 2)),
        minutes: 35,
        category: 'English',
      ),
      FocusSession(
        id: _uuid.v4(),
        startedAt: now.subtract(const Duration(days: 4)),
        minutes: 70,
        category: 'Research',
      ),
    ];
  }
}

extension _FocusSessionCopy on FocusSession {
  FocusSession copyWithId(String id) {
    return FocusSession(
      id: id,
      startedAt: startedAt,
      minutes: minutes,
      category: category,
      completed: completed,
    );
  }
}
