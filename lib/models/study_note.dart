class StudyNote {
  const StudyNote({
    required this.id,
    required this.title,
    required this.content,
    required this.updatedAt,
    this.tags = const [],
    this.imagePath,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String content;
  final DateTime updatedAt;
  final List<String> tags;
  final String? imagePath;
  final bool isFavorite;

  StudyNote copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? updatedAt,
    List<String>? tags,
    String? imagePath,
    bool? isFavorite,
  }) {
    return StudyNote(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
      imagePath: imagePath ?? this.imagePath,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'updatedAt': updatedAt.toIso8601String(),
      'tags': tags,
      'imagePath': imagePath,
      'isFavorite': isFavorite,
    };
  }

  factory StudyNote.fromMap(Map<String, dynamic> map) {
    return StudyNote(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      tags: List<String>.from(map['tags'] as List? ?? const []),
      imagePath: map['imagePath'] as String?,
      isFavorite: map['isFavorite'] as bool? ?? false,
    );
  }
}
