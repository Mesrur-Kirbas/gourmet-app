class SharedVisitSummary {
  const SharedVisitSummary({
    required this.id,
    required this.placeName,
    required this.city,
    required this.district,
    required this.visitedAt,
    this.rating,
  });
  final String id, placeName, city, district;
  final DateTime visitedAt;
  final double? rating;
  factory SharedVisitSummary.fromMap(Map<String, Object?> m) =>
      SharedVisitSummary(
        id: m['id'] as String,
        placeName: m['name'] as String,
        city: m['city'] as String,
        district: m['district'] as String,
        visitedAt: DateTime.parse(m['visited_at'] as String).toLocal(),
        rating: (m['rating'] as num?)?.toDouble(),
      );
}

class SharedReviewDetail {
  const SharedReviewDetail({
    required this.userId,
    required this.userName,
    required this.rating,
    this.note,
  });
  final String userId, userName;
  final double rating;
  final String? note;
  factory SharedReviewDetail.fromMap(Map<String, Object?> m) =>
      SharedReviewDetail(
        userId: m['user_id'] as String,
        userName: m['display_name'] as String,
        rating: (m['rating'] as num).toDouble(),
        note: m['note'] as String?,
      );
}
