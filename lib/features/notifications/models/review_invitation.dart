class ReviewInvitation {
  const ReviewInvitation({
    required this.id,
    required this.collectionId,
    required this.collectionName,
    required this.senderName,
    this.visitId,
    this.placeName,
  });
  final String id;
  final String collectionId;
  final String collectionName;
  final String senderName;
  final String? visitId;
  final String? placeName;
  factory ReviewInvitation.fromMap(Map<String, Object?> map) =>
      ReviewInvitation(
        id: map['id']! as String,
        collectionId: map['collection_id']! as String,
        collectionName: map['collection_name']! as String,
        senderName: map['sender_name']! as String,
        visitId: map['visit_id'] as String?,
        placeName: map['place_name'] as String?,
      );
}
