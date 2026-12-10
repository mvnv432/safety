import 'package:flutter/material.dart';

import '../models/health_status.dart';
import '../state/race_controller.dart';
import '../theme/app_theme.dart';
import '../utils/health_evaluator.dart';
import '../widgets/runner_health_summary.dart';
import '../widgets/vital_card.dart';
import '../widgets/vital_history_chart.dart';
import '../widgets/health_event_history.dart';

class RunnerDetailsScreen extends StatelessWidget {
  final int deviceId;
  final RaceController controller;

  const RunnerDetailsScreen({
    super.key,
    required this.deviceId,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Runner #$deviceId')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, child) {
            final runner = controller.store.getRunner(deviceId);

            if (runner == null) {
              return const Center(child: Text('Runner not found.'));
            }

            final bloodPressureStatus = HealthEvaluator.bloodPressure(
              runner.systolicBP,
              runner.diastolicBP,
            );

            final history = runner.vitalHistory.samples;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        size: 8,
                        color: controller.isConnected
                            ? AppTheme.normal
                            : AppTheme.unknown,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        controller.isConnected
                            ? 'Live monitoring'
                            : controller.connectionStatus,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  RunnerHealthSummary(runner: runner),

                  const SizedBox(height: 24),

                  const Text(
                    'Current measurements',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 130,
                    children: [
                      VitalCard(
                        label: 'Heart rate',
                        value: runner.heartRate?.toStringAsFixed(0) ?? '--',
                        unit: 'BPM',
                        icon: Icons.favorite_border,
                        status: HealthEvaluator.heartRate(runner.heartRate),
                      ),
                      VitalCard(
                        label: 'Breathing rate',
                        value: runner.breathRate?.toStringAsFixed(0) ?? '--',
                        unit: 'BrPM',
                        icon: Icons.air,
                        status: HealthEvaluator.breathRate(runner.breathRate),
                      ),
                      VitalCard(
                        label: 'Blood pressure',
                        value:
                            runner.systolicBP == null ||
                                runner.diastolicBP == null
                            ? '--'
                            : '${runner.systolicBP}/${runner.diastolicBP}',
                        unit: 'mmHg',
                        icon: Icons.monitor_heart_outlined,
                        status: bloodPressureStatus,
                      ),
                      VitalCard(
                        label: 'Blood oxygen',
                        value: runner.bloodOxygen?.toString() ?? '--',
                        unit: '%',
                        icon: Icons.water_drop_outlined,
                        status: HealthEvaluator.bloodOxygen(runner.bloodOxygen),
                      ),
                      VitalCard(
                        label: 'Temperature',
                        value: runner.temperature?.toStringAsFixed(1) ?? '--',
                        unit: '°C',
                        icon: Icons.thermostat,
                        status: HealthEvaluator.temperature(runner.temperature),
                      ),
                      VitalCard(
                        label: 'Distance',
                        value: runner.distanceKm.toStringAsFixed(2),
                        unit: 'km',
                        icon: Icons.directions_run,
                      ),
                      
                    ],
                  ), // Close GridView.count here

                  const Text(
                    'Measurement history',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  VitalHistoryChart(
                    samples: history,
                    type: VitalChartType.heartRate,
                  ),

                  const SizedBox(height: 16),

                  VitalHistoryChart(
                    samples: history,
                    type: VitalChartType.breathRate,
                  ),

                  const SizedBox(height: 24),

                  HealthEventHistory(events: runner.eventHistory),

                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

 
}
