class DemoUser {
  const DemoUser({
    required this.id,
    required this.username,
    required this.displayName,
    required this.createdAt,
  });

  final String id;
  final String username;
  final String displayName;
  final DateTime createdAt;

  Map<String, Object> toMap() => {
    'id': id,
    'username': username,
    'display_name': displayName,
    'created_at': createdAt.toIso8601String(),
  };
}
