enum TaskPriority { low, medium, high, urgent }

extension TaskPriorityLabel on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.urgent:
        return 'Urgent';
    }
  }

  int get weight {
    switch (this) {
      case TaskPriority.low:
        return 1;
      case TaskPriority.medium:
        return 2;
      case TaskPriority.high:
        return 3;
      case TaskPriority.urgent:
        return 4;
    }
  }
}

class StudyTask {
  const StudyTask({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.deadline,
    required this.priority,
    this.isCompleted = false,
    this.estimatedMinutes = 45,
    this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final DateTime deadline;
  final TaskPriority priority;
  final bool isCompleted;
  final int estimatedMinutes;
  final DateTime? createdAt;

  bool get isOverdue => !isCompleted && deadline.isBefore(DateTime.now());

  StudyTask copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    DateTime? deadline,
    TaskPriority? priority,
    bool? isCompleted,
    int? estimatedMinutes,
    DateTime? createdAt,
  }) {
    return StudyTask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      deadline: deadline ?? this.deadline,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'deadline': deadline.toIso8601String(),
      'priority': priority.name,
      'isCompleted': isCompleted,
      'estimatedMinutes': estimatedMinutes,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory StudyTask.fromMap(Map<String, dynamic> map) {
    return StudyTask(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      category: map['category'] as String? ?? 'General',
      deadline:
          DateTime.tryParse(map['deadline'] as String? ?? '') ?? DateTime.now(),
      priority: TaskPriority.values.firstWhere(
        (priority) => priority.name == map['priority'],
        orElse: () => TaskPriority.medium,
      ),
      isCompleted: map['isCompleted'] as bool? ?? false,
      estimatedMinutes: map['estimatedMinutes'] as int? ?? 45,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? ''),
    );
  }
}
