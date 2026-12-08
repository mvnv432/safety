import 'dart:async';

import 'package:flutter/material.dart';

import '../services/websocket_service.dart';
import '../state/race_store.dart';
import '../models/health_status.dart';
import '../utils/health_evaluator.dart';

class DebugScreen extends StatefulWidget {
  const DebugScreen({super.key});

  @override
  State<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen> {
  final _service = WebSocketService(baseUrl: 'ws://10.0.2.2:8080');

  final _raceStore = RaceStore();

  int _timeReports = 0;
  int _eventReports = 0;

  int _timeReportsPerSecond = 0;
  int _eventReportsPerSecond = 0;

  String _connectionStatus = 'Connecting...';

  Timer? _timer;
  StreamSubscription? _timeSubscription;
  StreamSubscription? _eventSubscription;

  @override
  void initState() {
    super.initState();
    _connect();
  }

  Future<void> _connect() async {
    try {
      await _service.connect();

      if (!mounted) return;

      _timeSubscription = _service.timeReports.listen((report) {
        if (report.deviceId == 322) {
          debugPrint(
            'Device: ${report.deviceId}, '
            'Timestamp: ${report.timestamp}, '
            'Heartbeats: ${report.heartbeats}, '
            'Breaths: ${report.breaths}',
          );
        }

        _raceStore.processTimeReport(report);
        _timeReports++;
      });

      // _eventSubscription = _service.eventReports.listen((report) {
      //   _raceStore.processEventReport(report);
      //   _eventReports++;
      // });

      _eventSubscription = _service.eventReports.listen((report) {
        debugPrint(
          'Device: ${report.deviceId}, '
          'Timestamp: ${report.timestamp}, '
          'Event: ${report.eventId}, '
          'Data: ${report.eventData}',
        );

        _raceStore.processEventReport(report);
        _eventReports++;
      });

      setState(() {
        _connectionStatus = 'Connected';
      });

      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() {
          _timeReportsPerSecond = _timeReports;
          _eventReportsPerSecond = _eventReports;

          _timeReports = 0;
          _eventReports = 0;
        });
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _connectionStatus = 'Error: $error';
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timeSubscription?.cancel();
    _eventSubscription?.cancel();
    _service.disconnect();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final healthCounts = <HealthStatus, int>{
      for (final status in HealthStatus.values) status: 0,
    };

    for (final runner in _raceStore.runners) {
      healthCounts[runner.health.status] =
          healthCounts[runner.health.status]! + 1;
    }

    final runners = _raceStore.runners;

    final hrCount = runners.where((r) => r.heartRate != null).length;

    final brCount = runners.where((r) => r.breathRate != null).length;

    final bpCount = runners
        .where((r) => r.systolicBP != null && r.diastolicBP != null)
        .length;

    final oxygenCount = runners.where((r) => r.bloodOxygen != null).length;

    final tempCount = runners.where((r) => r.temperature != null).length;

    final reasonCounts = <String, int>{};

    for (final runner in _raceStore.runners) {
      for (final reason in runner.health.reasons) {
        reasonCounts.update(reason, (count) => count + 1, ifAbsent: () => 1);
      }
    }

    int countHeartEmergencies = 0;
    int preciseHeartEmergencies = 0;

    int countBreathEmergencies = 0;
    int preciseBreathEmergencies = 0;

    for (final runner in _raceStore.runners) {
      if (HealthEvaluator.heartRate(runner.heartRate) ==
          HealthStatus.emergency) {
        countHeartEmergencies++;
      }

      if (HealthEvaluator.heartRate(runner.preciseHeartRate) ==
          HealthStatus.emergency) {
        preciseHeartEmergencies++;
      }

      if (HealthEvaluator.breathRate(runner.breathRate) ==
          HealthStatus.emergency) {
        countBreathEmergencies++;
      }

      if (HealthEvaluator.breathRate(runner.preciseBreathRate) ==
          HealthStatus.emergency) {
        preciseBreathEmergencies++;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('StrideSense Debug')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: $_connectionStatus'),
            const SizedBox(height: 16),
            Text('Devices: ${_raceStore.runnerCount}'),
            Text('Time reports/s: $_timeReportsPerSecond'),
            Text('Event reports/s: $_eventReportsPerSecond'),
            const SizedBox(height: 24),
            const Text(
              'Runner samples',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...reasonCounts.entries.map(
              (entry) => Text('${entry.key}: ${entry.value}'),
            ),

            ..._raceStore.runners.take(5).map((runner) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Runner ${runner.deviceId} - ${runner.health.status.name}',
                ),
                subtitle: Text(
                  'HR: ${runner.heartRate?.toStringAsFixed(0) ?? '--'}'
                  ' → ${runner.preciseHeartRate?.toStringAsFixed(1) ?? '--'}\n'
                  'BR: ${runner.breathRate?.toStringAsFixed(0) ?? '--'}'
                  ' → ${runner.preciseBreathRate?.toStringAsFixed(1) ?? '--'}\n'
                  'Distance: ${runner.distanceKm.toStringAsFixed(2)} km',
                ),
              );
            }),
            const SizedBox(height: 16),

            Text('Normal: ${healthCounts[HealthStatus.normal]}'),
            Text('Warning: ${healthCounts[HealthStatus.warning]}'),
            Text('Emergency: ${healthCounts[HealthStatus.emergency]}'),
            Text('Unknown: ${healthCounts[HealthStatus.unknown]}'),
            Text('HR available: $hrCount'),
            Text('BR available: $brCount'),
            Text('BP available: $bpCount'),
            Text('Oxygen available: $oxygenCount'),
            Text('Temperature available: $tempCount'),

            const SizedBox(height: 16),
            const Text('Calculation comparison'),

            Text('HR emergency (count): $countHeartEmergencies'),
            Text('HR emergency (precise): $preciseHeartEmergencies'),

            Text('BR emergency (count): $countBreathEmergencies'),
            Text('BR emergency (precise): $preciseBreathEmergencies'),
          ],
        ),
      ),
    );
  }
}
