import '../models/health_status.dart';
import '../models/health_assessment.dart';
import '../models/runner_state.dart';

class HealthEvaluator {
  // here are the assignment tresholds
  static HealthStatus heartRate(double? value) {
    if (value == null) return HealthStatus.unknown;

    if (value >= 60 && value <= 150) {
      return HealthStatus.normal;
    }

    if (value >= 40 && value <= 170) {
      return HealthStatus.warning;
    }

    return HealthStatus.emergency;
  }

  static HealthStatus breathRate(double? value) {
    if (value == null) return HealthStatus.unknown;

    if (value >= 45 && value <= 60) {
      return HealthStatus.normal;
    }

    if (value >= 25 && value <= 85) {
      return HealthStatus.warning;
    }

    return HealthStatus.emergency;
  }

  static HealthStatus systolicBP(int? value) {
    if (value == null) return HealthStatus.unknown;

    if (value < 130) return HealthStatus.normal;
    if (value <= 140) return HealthStatus.warning;

    return HealthStatus.emergency;
  }

  static HealthStatus diastolicBP(int? value) {
    if (value == null) return HealthStatus.unknown;

    if (value < 80) return HealthStatus.normal;
    if (value <= 90) return HealthStatus.warning;

    return HealthStatus.emergency;
  }

  static HealthStatus bloodOxygen(int? value) {
    if (value == null || value < 0 || value > 100) {
      return HealthStatus.unknown;
    }

    if (value >= 95) return HealthStatus.normal;
    if (value >= 90) return HealthStatus.warning;

    return HealthStatus.emergency;
  }

  static HealthStatus temperature(double? value) {
    if (value == null) return HealthStatus.unknown;

    if (value < 36) return HealthStatus.unknown;
    if (value <= 38.5) return HealthStatus.normal;
    if (value <= 39) return HealthStatus.warning;

    return HealthStatus.emergency;
  }

  // evaluate overall health
  static HealthAssessment evaluate(RunnerState runner) {
    final vitals = {
      'Heart rate': heartRate(runner.heartRate),
      'Breath rate': breathRate(runner.breathRate),
      'Systolic BP': systolicBP(runner.systolicBP),
      'Diastolic BP': diastolicBP(runner.diastolicBP),
      'Blood oxygen': bloodOxygen(runner.bloodOxygen),
      'Temperature': temperature(runner.temperature),
    };

    int warnings = 0;
    int emergencies = 0;
    

    final reasons = <String>[];

    for (final entry in vitals.entries) {
      switch (entry.value) {
        case HealthStatus.warning:
          warnings++;
          reasons.add('${entry.key}: Warning');
          break;

        case HealthStatus.emergency:
          emergencies++;
          reasons.add('${entry.key}: Emergency');
          break;

        case HealthStatus.unknown:
          
          break;

        case HealthStatus.normal:
          break;
      }
    }

    HealthStatus status;

    if (emergencies > 0 || warnings >= 2) {
      status = HealthStatus.emergency;
    } else if (warnings == 1) {
      status = HealthStatus.warning;
    } else if (runner.heartRate == null || runner.breathRate == null) {
      status = HealthStatus.unknown;
    } else {
      status = HealthStatus.normal;
    }
    

    return HealthAssessment(status: status, reasons: reasons);
  }

  static HealthStatus bloodPressure(int? systolic, int? diastolic) {
    final systolicStatus = systolicBP(systolic);
    final diastolicStatus = diastolicBP(diastolic);

    if (systolicStatus == HealthStatus.emergency ||
        diastolicStatus == HealthStatus.emergency) {
      return HealthStatus.emergency;
    }

    if (systolicStatus == HealthStatus.warning ||
        diastolicStatus == HealthStatus.warning) {
      return HealthStatus.warning;
    }

    if (systolicStatus == HealthStatus.unknown ||
        diastolicStatus == HealthStatus.unknown) {
      return HealthStatus.unknown;
    }

    return HealthStatus.normal;
  }
}
