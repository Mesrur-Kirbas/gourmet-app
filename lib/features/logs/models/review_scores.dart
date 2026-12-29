class ReviewScores {
  const ReviewScores({
    required this.taste,
    required this.atmosphere,
    required this.service,
    required this.valueForMoney,
    required this.hygiene,
    this.note,
  });
  final double taste;
  final double atmosphere;
  final double service;
  final double valueForMoney;
  final double hygiene;
  final String? note;
  factory ReviewScores.fromMap(Map<String, Object?> map) => ReviewScores(
    taste: (map['taste'] as num).toDouble(),
    atmosphere: (map['atmosphere'] as num).toDouble(),
    service: (map['service'] as num).toDouble(),
    valueForMoney: (map['value_for_money'] as num).toDouble(),
    hygiene: (map['hygiene'] as num).toDouble(),
    note: map['note'] as String?,
  );
}
