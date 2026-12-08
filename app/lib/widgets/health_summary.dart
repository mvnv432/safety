import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class HealthSummary extends StatelessWidget {
  final int normal;
  final int warning;
  final int emergency;

  const HealthSummary({
    super.key,
    required this.normal,
    required this.warning,
    required this.emergency,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _summaryCard('Normal', normal, AppTheme.normal)),
        const SizedBox(width: 8),
        Expanded(child: _summaryCard('Warning', warning, AppTheme.warning)),
        const SizedBox(width: 8),
        Expanded(
          child: _summaryCard('Emergency', emergency, AppTheme.emergency),
        ),
      ],
    );
  }

  Widget _summaryCard(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
