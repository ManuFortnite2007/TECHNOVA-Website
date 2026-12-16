class LocalUser {
  final String id;
  final String? gymId;
  final String fullName;
  final String username;
  final String? email;
  final String role;
  final bool active;
  final String createdAt;
  final String updatedAt;

  const LocalUser({
    required this.id,
    required this.gymId,
    required this.fullName,
    required this.username,
    required this.email,
    required this.role,
    required this.active,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LocalUser.fromMap(Map<String, Object?> map) {
    return LocalUser(
      id: map['id'] as String,
      gymId: map['gym_id'] as String?,
      fullName: map['full_name'] as String,
      username: map['username'] as String,
      email: map['email'] as String?,
      role: map['role'] as String,
      active: (map['active'] as int) == 1,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }
}
