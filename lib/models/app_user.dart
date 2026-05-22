class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.photoUrl,
    this.level = 1,
    this.xp = 0,
    this.streak = 0,
  });

  final String id;
  final String name;
  final String email;
  final String? photoUrl;
  final int level;
  final int xp;
  final int streak;

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? photoUrl,
    int? level,
    int? xp,
    int? streak,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      streak: streak ?? this.streak,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'level': level,
      'xp': xp,
      'streak': streak,
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] as String? ?? '',
      name: map['name'] as String? ?? 'Student',
      email: map['email'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,
      level: map['level'] as int? ?? 1,
      xp: map['xp'] as int? ?? 0,
      streak: map['streak'] as int? ?? 0,
    );
  }
}
