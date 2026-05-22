class FocusSession {
  const FocusSession({
    required this.id,
    required this.startedAt,
    required this.minutes,
    this.category = 'Focus',
    this.completed = true,
  });

  final String id;
  final DateTime startedAt;
  final int minutes;
  final String category;
  final bool completed;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'startedAt': startedAt.toIso8601String(),
      'minutes': minutes,
      'category': category,
      'completed': completed,
    };
  }

  factory FocusSession.fromMap(Map<String, dynamic> map) {
    return FocusSession(
      id: map['id'] as String? ?? '',
      startedAt: DateTime.tryParse(map['startedAt'] as String? ?? '') ??
          DateTime.now(),
      minutes: map['minutes'] as int? ?? 25,
      category: map['category'] as String? ?? 'Focus',
      completed: map['completed'] as bool? ?? true,
    );
  }
}
