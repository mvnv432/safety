import 'package:flutter/material.dart';

import '../models/health_status.dart';
import '../theme/app_theme.dart';
import '../widgets/health_summary.dart';
import '../widgets/runner_tile.dart';
import 'login_screen.dart';
import '../models/runner_sort.dart';
import '../widgets/runner_list_controls.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _mockRunners = [
    (id: 237, distance: 4.82, hr: 142.0, br: 52.0, status: HealthStatus.normal),
    (
      id: 108,
      distance: 4.79,
      hr: 163.0,
      br: 56.0,
      status: HealthStatus.warning,
    ),
    (
      id: 322,
      distance: 4.75,
      hr: 183.0,
      br: 48.0,
      status: HealthStatus.emergency,
    ),
    (id: 94, distance: 4.71, hr: 138.0, br: 54.0, status: HealthStatus.normal),
    (id: 451, distance: 4.68, hr: 145.0, br: 58.0, status: HealthStatus.normal),
  ];

  RunnerSort _sort = RunnerSort.distanceDescending;
  HealthStatus? _filter;

  void _logout() {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final visibleRunners = _mockRunners.where((runner) {
      return _filter == null || runner.status == _filter;
    }).toList();

    visibleRunners.sort((a, b) {
      return switch (_sort) {
        RunnerSort.distanceDescending => b.distance.compareTo(a.distance),

        RunnerSort.distanceAscending => a.distance.compareTo(b.distance),

        RunnerSort.idAscending => a.id.compareTo(b.id),

        RunnerSort.idDescending => b.id.compareTo(a.id),
      };
    });

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.monitor_heart_outlined, color: AppTheme.primary),
            SizedBox(width: 8),
            Text('StrideSense'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.circle, size: 8, color: AppTheme.unknown),
                  const SizedBox(width: 8),
                  const Text(
                    'Demo data',
                    style: TextStyle(color: AppTheme.unknown, fontSize: 12),
                  ),
                  const Spacer(),
                  Text(
                    '${_mockRunners.length} runners',
                    style: const TextStyle(color: Colors.white54),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              HealthSummary(
                normal: _mockRunners
                    .where((r) => r.status == HealthStatus.normal)
                    .length,
                warning: _mockRunners
                    .where((r) => r.status == HealthStatus.warning)
                    .length,
                emergency: _mockRunners
                    .where((r) => r.status == HealthStatus.emergency)
                    .length,
              ),

              const SizedBox(height: 24),

              RunnerListControls(
                sort: _sort,
                filter: _filter,
                onSortChanged: (sort) {
                  setState(() {
                    _sort = sort;
                  });
                },
                onFilterChanged: (filter) {
                  setState(() {
                    _filter = filter;
                  });
                },
              ),

              const SizedBox(height: 8),

              Text(
                'Showing ${visibleRunners.length} '
                'of ${_mockRunners.length} runners',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: visibleRunners.isEmpty
                    ? const Center(
                        child: Text(
                          'No runners match this filter.',
                          style: TextStyle(color: Colors.white54),
                        ),
                      )
                    : ListView.builder(
                        itemCount: visibleRunners.length,
                        itemBuilder: (context, index) {
                          final runner = visibleRunners[index];

                          return RunnerTile(
                            key: ValueKey(runner.id),
                            deviceId: runner.id,
                            distanceKm: runner.distance,
                            heartRate: runner.hr,
                            breathRate: runner.br,
                            status: runner.status,
                            onTap: () {
                              debugPrint('Selected runner ${runner.id}');
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
