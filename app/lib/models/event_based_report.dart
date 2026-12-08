class EventBasedReport {
  final int deviceId;
  final int timestamp;
  final int eventId;
  final List<int> eventData;

  const EventBasedReport({
    required this.deviceId,
    required this.timestamp,
    required this.eventId,
    required this.eventData,
  });

  factory EventBasedReport.fromJson(Map<String, dynamic> json) {
    return EventBasedReport(
      deviceId: json['device_id'] as int,
      timestamp: json['timestamp'] as int,
      eventId: json['event_id'] as int,
      eventData: List<int>.from(json['event_data'] ?? []),
    );
  }
}
