import '../models/runner_state.dart';
import '../models/time_based_report.dart';
import '../models/event_based_report.dart';
import '../utils/health_evaluator.dart';

class RaceStore {
  final Map<int, RunnerState> _runners = {};

  int get runnerCount => _runners.length;

  Iterable<RunnerState> get runners => _runners.values;

  RunnerState? getRunner(int deviceId) {
    return _runners[deviceId];
  }

  // putIfAbsent() method use: if runner already exists, get its state. 
  // otherwise create one and insert into the map
  RunnerState _getOrCreateRunner(int deviceId) {
    return _runners.putIfAbsent(
      deviceId,
      () => RunnerState(deviceId: deviceId),
    );
  }

  void processTimeReport(TimeBasedReport report) {
    final runner = _getOrCreateRunner(report.deviceId);

    runner.updateTimeReport(report);
    runner.health = HealthEvaluator.evaluate(runner);
  }

  void processEventReport(EventBasedReport report) {
    final runner = _getOrCreateRunner(report.deviceId);

    runner.updateEventReport(report);
    runner.health = HealthEvaluator.evaluate(runner);
  }
  
  void clear() {
    _runners.clear();
  }
}
