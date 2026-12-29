class SharedVisit {
  const SharedVisit({
    required this.id,
    required this.placeName,
    required this.city,
    required this.district,
  });
  final String id;
  final String placeName;
  final String city;
  final String district;
  factory SharedVisit.fromMap(Map<String, Object?> m) => SharedVisit(
    id: m['id'] as String,
    placeName: m['name'] as String,
    city: m['city'] as String,
    district: m['district'] as String,
  );
}
