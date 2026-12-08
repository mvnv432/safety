class TimeBasedReport {
  final int deviceId;
  final int timestamp;
  final int distance;
  final List<int> heartbeats;
  final List<int> breaths;

  const TimeBasedReport({
    required this.deviceId,
    required this.timestamp,
    required this.distance,
    required this.heartbeats,
    required this.breaths,
  });

  factory TimeBasedReport.fromJson(Map<String, dynamic> json) {
    return TimeBasedReport(
      deviceId: json['device_id'] as int,
      timestamp: json['timestamp'] as int,
      distance: json['distance'] as int,
      heartbeats: List<int>.from(json['heartbeats'] ?? []),
      breaths: List<int>.from(json['breaths'] ?? []),
    );
  }
}
