class FavoriteRoute {
  final String id;
  final String lineNumber;
  final String origin;
  final String destination;
  final String estimatedTime;
  final bool hasWheelchairAccess;

  const FavoriteRoute({
    required this.id, required this.lineNumber,
    required this.origin, required this.destination,
    required this.estimatedTime, this.hasWheelchairAccess = true,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'lineNumber': lineNumber, 'origin': origin,
    'destination': destination, 'estimatedTime': estimatedTime,
    'hasWheelchairAccess': hasWheelchairAccess,
  };

  factory FavoriteRoute.fromMap(Map<String, dynamic> map) => FavoriteRoute(
    id: map['id'] ?? '', lineNumber: map['lineNumber'] ?? '',
    origin: map['origin'] ?? '', destination: map['destination'] ?? '',
    estimatedTime: map['estimatedTime'] ?? '',
    hasWheelchairAccess: map['hasWheelchairAccess'] ?? true,
  );

  String get accessibilityLabel =>
      'Rota favorita: Linha $lineNumber, de $origin até $destination, '
      'tempo estimado $estimatedTime.';
}
