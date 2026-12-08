import 'package:flutter/material.dart';

import '../models/health_status.dart';
import '../models/runner_sort.dart';

class RunnerListControls extends StatelessWidget {
  final RunnerSort sort;
  final HealthStatus? filter;

  final ValueChanged<RunnerSort> onSortChanged;
  final ValueChanged<HealthStatus?> onFilterChanged;

  const RunnerListControls({
    super.key,
    required this.sort,
    required this.filter,
    required this.onSortChanged,
    required this.onFilterChanged,
  });

  String _sortLabel(RunnerSort sort) {
    return switch (sort) {
      RunnerSort.distanceDescending => 'Distance ↓',
      RunnerSort.distanceAscending => 'Distance ↑',
      RunnerSort.idAscending => 'Device ID ↑',
      RunnerSort.idDescending => 'Device ID ↓',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Runners',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            DropdownButton<RunnerSort>(
              value: sort,
              underline: const SizedBox.shrink(),
              items: RunnerSort.values.map((option) {
                return DropdownMenuItem(
                  value: option,
                  child: Text(_sortLabel(option)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  onSortChanged(value);
                }
              },
            ),
          ],
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _filterChip('All', null),

              ...HealthStatus.values.map((status) {
                final label =
                    status.name[0].toUpperCase() + status.name.substring(1);

                return _filterChip(label, status);
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _filterChip(String label, HealthStatus? status) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: filter == status,
        onSelected: (_) => onFilterChanged(status),
      ),
    );
  }
}
