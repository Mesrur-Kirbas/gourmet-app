class DishReview {
  const DishReview({
    required this.id,
    required this.name,
    required this.rating,
    this.note,
  });
  final String id;
  final String name;
  final double rating;
  final String? note;
  factory DishReview.fromMap(Map<String, Object?> map) => DishReview(
    id: map['id']! as String,
    name: map['name']! as String,
    rating: (map['rating']! as num).toDouble(),
    note: map['note'] as String?,
  );
}
