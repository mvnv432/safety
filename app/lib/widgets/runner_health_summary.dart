import 'package:flutter/material.dart';

import '../models/runner_state.dart';
import '../theme/app_theme.dart';
import 'health_badge.dart';

class RunnerHealthSummary extends StatelessWidget {
  final RunnerState runner;

  const RunnerHealthSummary({super.key, required this.runner});

  @override
  Widget build(BuildContext context) {
    final health = runner.health;
    final color = HealthBadge.colorFor(health.status);

    final timestamp = runner.lastTimeReportTimestamp;

    final lastReport = timestamp == null
        ? '--'
        : TimeOfDay.fromDateTime(DateTime.fromMillisecondsSinceEpoch(timestamp))
              .format(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.monitor_heart_outlined, color: color),
              const SizedBox(width: 8),
              const Text('Health status', style: TextStyle(fontSize: 16)),
              const Spacer(),
              HealthBadge(status: health.status),
            ],
          ),
          const SizedBox(height: 12),
          if (health.reasons.isEmpty)
            const Text(
              'No active health alerts.',
              style: TextStyle(color: Colors.white70),
            )
          else
            ...health.reasons.map(
              (reason) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(reason, style: TextStyle(color: color)),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            'Last report: $lastReport',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
