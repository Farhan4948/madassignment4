class Activity {
  String id;
  double latitude;
  double longitude;
  String? imagePath;
  DateTime timestamp;

  Activity({
    required this.id,
    required this.latitude,
    required this.longitude,
    this.imagePath,
    required this.timestamp,
  });

  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'],
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      imagePath: json['imagePath'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'latitude': latitude,
    'longitude': longitude,
    'imagePath': imagePath,
    'timestamp': timestamp.toIso8601String(),
  };
}
