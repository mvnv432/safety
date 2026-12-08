import 'package:flutter/material.dart';

import '../models/health_status.dart';
import '../theme/app_theme.dart';
import 'health_badge.dart';

class RunnerTile extends StatelessWidget {
  final int deviceId;
  final double distanceKm;
  final double? heartRate;
  final double? breathRate;
  final HealthStatus status;
  final VoidCallback? onTap;

  const RunnerTile({
    super.key,
    required this.deviceId,
    required this.distanceKm,
    required this.heartRate,
    required this.breathRate,
    required this.status,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppTheme.surface,
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    Icons.circle,
                    size: 10,
                    color: HealthBadge.colorFor(status),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Runner #$deviceId',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  HealthBadge(status: status),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, color: Colors.white38),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _metric(
                    Icons.favorite_border,
                    heartRate?.toStringAsFixed(0) ?? '--',
                    'BPM',
                  ),
                  _metric(
                    Icons.air,
                    breathRate?.toStringAsFixed(0) ?? '--',
                    'BrPM',
                  ),
                  _metric(
                    Icons.directions_run,
                    distanceKm.toStringAsFixed(2),
                    'km',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metric(IconData icon, String value, String unit) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.white54),
        const SizedBox(width: 6),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(width: 4),
        Text(unit, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }
}
