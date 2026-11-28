class DiaryEntry {
  const DiaryEntry({
    required this.photoPath,
    required this.caption,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.createdAt,
  });

  final String photoPath;
  final String caption;
  final double latitude;
  final double longitude;
  final double accuracy;
  final DateTime createdAt;

  String get coordinates => formatCoordinates(latitude, longitude);

  Map<String, dynamic> toJson() => {
    'photo': photoPath.split('/').last,
    'caption': caption,
    'latitude': latitude,
    'longitude': longitude,
    'accuracy': accuracy,
    'createdAt': createdAt.toIso8601String(),
  };

  factory DiaryEntry.fromJson(Map<String, dynamic> json, String photosDir) {
    return DiaryEntry(
      photoPath: '$photosDir/${json['photo']}',
      caption: json['caption'] ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      accuracy: (json['accuracy'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

String formatCoordinates(double latitude, double longitude) {
  final lat =
      '${latitude.abs().toStringAsFixed(4)}° ${latitude >= 0 ? 'N' : 'S'}';
  final lng =
      '${longitude.abs().toStringAsFixed(4)}° ${longitude >= 0 ? 'E' : 'W'}';
  return '$lat, $lng';
}

String formatTimestamp(DateTime t) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${t.year}-${two(t.month)}-${two(t.day)} '
      '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
}
