import 'time_based_report.dart';
import 'event_based_report.dart';
import 'health_status.dart';
import 'health_assessment.dart';
import '../utils/rolling_rate.dart';
import 'vital_sample.dart';
import '../utils/vital_history.dart';
import 'health_event.dart';
import '../utils/health_evaluator.dart';

class RunnerState {
  final int deviceId;

  int distance = 0;

  int? lastTimeReportTimestamp;
  int? lastEventReportTimestamp;

  int? systolicBP;
  int? diastolicBP;
  int? bloodOxygen;
  double? temperature;

  final _heartbeats = RollingRate();
  final _breaths = RollingRate();

  final vitalHistory = VitalHistory();

  RunnerState({required this.deviceId});

  double? get heartRate => _heartbeats.perMinute;

  double? get breathRate => _breaths.perMinute;

  double get distanceKm => distance / 100000;

  final List<HealthEvent> _eventHistory = [];

  List<HealthEvent> get eventHistory =>
      List.unmodifiable(_eventHistory.reversed);


  HealthAssessment health = const HealthAssessment(
    status: HealthStatus.unknown,
  );

  void updateTimeReport(TimeBasedReport report) {
    final previousTimestamp = lastTimeReportTimestamp;

    if (previousTimestamp != null) {
      if (report.timestamp <= previousTimestamp) {
        return;
      }

      if (report.timestamp - previousTimestamp > 1500) {
        _heartbeats.clear();
        _breaths.clear();
      }
    }

    distance = report.distance;
    lastTimeReportTimestamp = report.timestamp;

    _heartbeats.add(report.heartbeats, report.timestamp);

    _breaths.add(report.breaths, report.timestamp);

    vitalHistory.add(
      VitalSample(
        timestamp: report.timestamp,
        heartRate: heartRate,
        breathRate: breathRate,
      ),
    );
  }

  void updateEventReport(EventBasedReport report) {
    final data = report.eventData;

    switch (report.eventId) {
      case 1:
        if (data.length < 2) return;

        final systolic = data[0];
        final diastolic = data[1];

        final changed = systolicBP != systolic || diastolicBP != diastolic;

        systolicBP = systolic;
        diastolicBP = diastolic;

        if (changed) {
          _eventHistory.add(
            HealthEvent(
              timestamp: report.timestamp,
              eventId: report.eventId,
              label: 'Blood pressure',
              value: '$systolic/$diastolic mmHg',
              status: HealthEvaluator.bloodPressure(systolic, diastolic),
            ),
          );
        }

        break;

      case 2:
        if (data.isEmpty) return;

        final oxygen = data[0];
        final changed = bloodOxygen != oxygen;

        bloodOxygen = oxygen;

        if (changed) {
          _eventHistory.add(
            HealthEvent(
              timestamp: report.timestamp,
              eventId: report.eventId,
              label: 'Blood oxygen',
              value: '$oxygen%',
              status: HealthEvaluator.bloodOxygen(oxygen),
            ),
          );
        }

        break;

      case 3:
        if (data.isEmpty) return;

        final temp = data[0] / 10.0;
        final changed = temperature != temp;

        temperature = temp;

        if (changed) {
          _eventHistory.add(
            HealthEvent(
              timestamp: report.timestamp,
              eventId: report.eventId,
              label: 'Temperature',
              value: '${temp.toStringAsFixed(1)} °C',
              status: HealthEvaluator.temperature(temp),
            ),
          );
        }

        break;

      default:
        return;
    }

    lastEventReportTimestamp = report.timestamp;
  }
}
