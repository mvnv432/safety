import '../utils/rolling_average.dart';

import 'time_based_report.dart';
import 'event_based_report.dart';
import 'health_status.dart';
import 'health_assessment.dart';
import '../utils/rolling_rate.dart';

class RunnerState {
  final int deviceId;

  int distance = 0;

  int? lastTimeReportTimestamp;
  int? lastEventReportTimestamp;

  int? systolicBP;
  int? diastolicBP;
  int? bloodOxygen;
  double? temperature;

  final _heartbeats = RollingAverage();
  final _breaths = RollingAverage();

  RunnerState({required this.deviceId});

  double? get heartRate => _heartbeats.isReady ? _heartbeats.perMinute : null;

  double? get breathRate => _breaths.isReady ? _breaths.perMinute : null;

  double get distanceKm => distance / 100000;
  final _preciseHeartbeats = RollingRate();
  final _preciseBreaths = RollingRate();

  double? get preciseHeartRate => _preciseHeartbeats.perMinute;
  double? get preciseBreathRate => _preciseBreaths.perMinute;

  HealthAssessment health = const HealthAssessment(
    status: HealthStatus.unknown,
  );

  void updateTimeReport(TimeBasedReport report) {
    final previous = lastTimeReportTimestamp;

    if (previous != null) {
      // Ignore duplicate or older reports.
      if (report.timestamp <= previous) return;

      // Reset averages if a report was missed.
      if (report.timestamp - previous > 1500) {
        _heartbeats.clear();
        _breaths.clear();
        _preciseHeartbeats.clear();
        _preciseBreaths.clear();
      }
    }

    distance = report.distance;
    lastTimeReportTimestamp = report.timestamp;

    _heartbeats.add(report.heartbeats.length);
    _breaths.add(report.breaths.length);

    _preciseHeartbeats.add(report.heartbeats);
    _preciseBreaths.add(report.breaths);
  }

  void updateEventReport(EventBasedReport report) {
    final data = report.eventData;

    switch (report.eventId) {
      case 1:
        if (data.length != 2) return;

        systolicBP = data[0];
        diastolicBP = data[1];
        break;

      case 2:
        if (data.length != 1) return;

        bloodOxygen = data[0];
        break;

      case 3:
        if (data.length != 1) return;

        temperature = data[0] / 10.0;
        break;

      default:
        return;
    }

    lastEventReportTimestamp = report.timestamp;
  }
}
