enum CollectionType { defaultList, personal, collaborative }

class GourmetCollection {
  const GourmetCollection({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.color,
    required this.type,
    required this.createdAt,
    this.description,
  });

  final String id;
  final String ownerId;
  final String name;
  final String? description;
  final int color;
  final CollectionType type;
  final DateTime createdAt;

  bool get isDefaultList => type == CollectionType.defaultList;

  factory GourmetCollection.fromMap(Map<String, Object?> map) {
    return GourmetCollection(
      id: map['id']! as String,
      ownerId: map['owner_id']! as String,
      name: map['name']! as String,
      description: map['description'] as String?,
      color: map['color']! as int,
      type: CollectionType.values.byName(map['type']! as String),
      createdAt: DateTime.parse(map['created_at']! as String),
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'owner_id': ownerId,
    'name': name,
    'description': description,
    'color': color,
    'type': type.name,
    'created_at': createdAt.toIso8601String(),
  };
}
