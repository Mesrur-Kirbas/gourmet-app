class ExperienceLog {
  const ExperienceLog({
    required this.visitId,
    required this.placeName,
    required this.city,
    required this.district,
    required this.visitedAt,
    required this.overallRating,
    this.hasOwnReview = true,
    this.note,
  });

  final String visitId;
  final String placeName;
  final String city;
  final String district;
  final DateTime visitedAt;
  final double overallRating;
  final bool hasOwnReview;
  final String? note;

  factory ExperienceLog.fromMap(Map<String, Object?> map) => ExperienceLog(
    visitId: map['visit_id']! as String,
    placeName: map['place_name']! as String,
    city: map['city']! as String,
    district: map['district']! as String,
    visitedAt: DateTime.parse(map['visited_at']! as String),
    overallRating: (map['overall_rating'] as num?)?.toDouble() ?? 0,
    hasOwnReview: map['review_id'] != null,
    note: map['note'] as String?,
  );
}
