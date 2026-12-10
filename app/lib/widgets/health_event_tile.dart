import 'package:flutter/material.dart';

import '../models/health_event.dart';
import '../theme/app_theme.dart';
import 'health_badge.dart';

class HealthEventTile extends StatelessWidget {
  final HealthEvent event;

  const HealthEventTile({super.key, required this.event});

  IconData get _icon {
    switch (event.eventId) {
      case 1:
        return Icons.monitor_heart_outlined;
      case 2:
        return Icons.water_drop_outlined;
      case 3:
        return Icons.thermostat;
      default:
        return Icons.info_outline;
    }
  }

  String get _formattedTime {
    final time = DateTime.fromMillisecondsSinceEpoch(event.timestamp);

    final hours = time.hour.toString().padLeft(2, '0');
    final minutes = time.minute.toString().padLeft(2, '0');
    final seconds = time.second.toString().padLeft(2, '0');

    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final color = HealthBadge.colorFor(event.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(_icon, color: color, size: 28),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.label,
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),
                const SizedBox(height: 4),
                Text(
                  event.value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              HealthBadge(status: event.status),

              const SizedBox(height: 6),

              Text(
                _formattedTime,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
