import 'health_status.dart';

// return status together with reasons
class HealthAssessment {
  final HealthStatus status;
  final List<String> reasons;

  const HealthAssessment({required this.status, this.reasons = const []});
}
