import '../models/health_status.dart';
import '../models/runner_state.dart';
import '../services/notification_service.dart';
import '../utils/health_evaluator.dart';
import 'package:flutter/foundation.dart';

enum AlertMode { all, eventsOnly, disabled }

class HealthAlertController {

  final Map<int, HealthStatus> _incidentSeverity = {};

  AlertMode _mode;

  AlertMode get mode => _mode;

  HealthAlertController({AlertMode mode = AlertMode.all}) : _mode = mode;

  void setMode(AlertMode mode) {
    if (_mode == mode) return;

    _mode = mode;
    _incidentSeverity.clear();
  }

  void evaluate(RunnerState runner) {
    if (_mode == AlertMode.disabled) return;

    final status = mode == AlertMode.all
        ? runner.health.status
        : _eventStatus(runner);

    if (status == HealthStatus.normal) {
      _incidentSeverity.remove(runner.deviceId);
      return;
    }

    if (status == HealthStatus.unknown) {
      return;
    }

    final previous = _incidentSeverity[runner.deviceId];

    if (previous == HealthStatus.emergency) {
      return;
    }

    if (previous == HealthStatus.warning && status == HealthStatus.warning) {
      return;
    }

    _incidentSeverity[runner.deviceId] = status;

    debugPrint(
      'ALERT TRIGGERED: '
      'Runner ${runner.deviceId}, '
      'Mode: ${mode.name}, '
      'Previous: ${previous?.name}, '
      'Current: ${status.name}',
    );

    NotificationService.showHealthAlert(
      deviceId: runner.deviceId,
      status: status,
      message: mode == AlertMode.all
          ? runner.health.reasons.join('\n')
          : _eventReasons(runner).join('\n'),
    );
  }

  Map<String, HealthStatus> _eventVitals(RunnerState runner) {
    return {
      'Systolic BP': HealthEvaluator.systolicBP(runner.systolicBP),
      'Diastolic BP': HealthEvaluator.diastolicBP(runner.diastolicBP),
      'Blood oxygen': HealthEvaluator.bloodOxygen(runner.bloodOxygen),
      'Temperature': HealthEvaluator.temperature(runner.temperature),
    };
  }

  HealthStatus _eventStatus(RunnerState runner) {
    final statuses = _eventVitals(runner).values;

    final emergencies = statuses
        .where((s) => s == HealthStatus.emergency)
        .length;

    final warnings = statuses.where((s) => s == HealthStatus.warning).length;

    if (emergencies > 0 || warnings >= 2) {
      return HealthStatus.emergency;
    }

    if (warnings == 1) {
      return HealthStatus.warning;
    }

    if (statuses.every((s) => s == HealthStatus.unknown)) {
      return HealthStatus.unknown;
    }

    return HealthStatus.normal;
  }

  List<String> _eventReasons(RunnerState runner) {
    return _eventVitals(runner).entries
        .where(
          (entry) =>
              entry.value == HealthStatus.warning ||
              entry.value == HealthStatus.emergency,
        )
        .map((entry) => '${entry.key}: ${entry.value.name}')
        .toList();
  }
}
