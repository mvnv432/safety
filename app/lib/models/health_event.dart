import 'health_status.dart';

class HealthEvent {
  final int timestamp;
  final int eventId;
  final String label;
  final String value;
  final HealthStatus status;

  const HealthEvent({
    required this.timestamp,
    required this.eventId,
    required this.label,
    required this.value,
    required this.status,
  });
}
