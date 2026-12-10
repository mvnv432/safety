import 'package:flutter/material.dart';

import '../models/health_event.dart';
import '../theme/app_theme.dart';
import 'health_event_tile.dart';

class HealthEventHistory extends StatelessWidget {
  final List<HealthEvent> events;

  const HealthEventHistory({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Event history',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const Spacer(),

            Text(
              '${events.length} events',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (events.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              children: [
                Icon(Icons.history, size: 32, color: Colors.white38),

                SizedBox(height: 12),

                Text(
                  'No health events recorded',
                  style: TextStyle(color: Colors.white70),
                ),

                SizedBox(height: 4),

                Text(
                  'Blood pressure, oxygen and temperature '
                  'changes will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          )
        else
          ...events.map((event) => HealthEventTile(event: event)),
      ],
    );
  }
}
