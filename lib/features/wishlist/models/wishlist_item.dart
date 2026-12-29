class WishlistItem {
  const WishlistItem({
    required this.id,
    required this.placeName,
    required this.city,
    required this.district,
    this.note,
  });
  final String id;
  final String placeName;
  final String city;
  final String district;
  final String? note;

  factory WishlistItem.fromMap(Map<String, Object?> map) => WishlistItem(
    id: map['id']! as String,
    placeName: map['place_name']! as String,
    city: map['city']! as String,
    district: map['district']! as String,
    note: map['note'] as String?,
  );
}
