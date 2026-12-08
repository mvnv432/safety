import 'package:flutter/material.dart';

import '../models/health_status.dart';
import '../theme/app_theme.dart';

class HealthBadge extends StatelessWidget {
  final HealthStatus status;

  const HealthBadge({super.key, required this.status});

  static Color colorFor(HealthStatus status) {
    return switch (status) {
      HealthStatus.normal => AppTheme.normal,
      HealthStatus.warning => AppTheme.warning,
      HealthStatus.emergency => AppTheme.emergency,
      HealthStatus.unknown => AppTheme.unknown,
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
