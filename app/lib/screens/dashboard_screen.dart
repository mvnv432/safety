import 'package:flutter/material.dart';
import 'dart:async';

import '../models/health_status.dart';
import '../theme/app_theme.dart';
import '../widgets/health_summary.dart';
import '../widgets/runner_tile.dart';
import 'login_screen.dart';
import '../models/runner_sort.dart';
import '../widgets/runner_list_controls.dart';
import '../state/race_controller.dart';
import 'runner_details_screen.dart';
import '../services/notification_service.dart';
import '../state/health_alert_controller.dart';
import '../widgets/notification_settings_dialog.dart';

class DashboardScreen extends StatefulWidget {
  final String serverUrl;

  const DashboardScreen({super.key, required this.serverUrl});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final RaceController _controller;

  bool _restarting = false;

  StreamSubscription<int>? _notificationSubscription;

  @override
  void initState() {
    super.initState();

    _initializeController();

    _notificationSubscription = NotificationService.notificationTaps.listen(
      _openRunner,
    );
  }

  void _initializeController({AlertMode mode = AlertMode.all}) {
    _controller = RaceController(serverUrl: widget.serverUrl);

    _controller.alerts.setMode(mode);

    _controller.addListener(_onRaceUpdated);
    _controller.connect();
  }

  void _onRaceUpdated() {
    if (!mounted) return;

    if (ModalRoute.of(context)?.isCurrent != true) return;

    setState(() {});
  }

  Future<void> _openRunner(int deviceId) async {
    if (!mounted || _restarting) return;

    final runner = _controller.store.getRunner(deviceId);

    if (runner == null) return;

    Navigator.of(context).popUntil((route) => route.isFirst);

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            RunnerDetailsScreen(deviceId: deviceId, controller: _controller),
      ),
    );

    // Refresh dashboard when returning from runner details.
    if (!mounted) return;

    setState(() {});
  }

  Future<void> _restartMonitoring() async {
    if (_restarting) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restart monitoring?'),
        content: const Text(
          'All current runner measurements, histories and '
          'notifications will be cleared.\n\n'
          'A new monitoring session will be started.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Restart'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true || _restarting) return;

    setState(() {
      _restarting = true;
    });

    try {
      await _controller.restartMonitoring();
    } finally {
      if (mounted) {
        setState(() {
          _restarting = false;
        });
      }
    }
  }

  Future<void> _openNotificationSettings() async {
    final mode = await showDialog<AlertMode>(
      context: context,
      builder: (_) =>
          NotificationSettingsDialog(currentMode: _controller.alerts.mode),
    );

    if (!mounted || mode == null) return;

    await NotificationService.clearAll();

    if (!mounted) return;

    setState(() {
      _controller.alerts.setMode(mode);
    });
  }

  IconData get _notificationIcon {
    return switch (_controller.alerts.mode) {
      AlertMode.all => Icons.notifications_active_outlined,
      AlertMode.eventsOnly => Icons.notifications_outlined,
      AlertMode.disabled => Icons.notifications_off_outlined,
    };
  }

  @override
  void dispose() {
    _notificationSubscription?.cancel();

    _controller.removeListener(_onRaceUpdated);
    _controller.dispose();

    super.dispose();
  }

  RunnerSort _sort = RunnerSort.distanceDescending;
  HealthStatus? _filter;

  void _logout() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => LoginScreen(serverUrl: widget.serverUrl),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final runners = _controller.store.runners;

    final visibleRunners = runners.where((runner) {
      return _filter == null || runner.health.status == _filter;
    }).toList();

    visibleRunners.sort((a, b) {
      final comparison = switch (_sort) {
        RunnerSort.distanceDescending => b.distance.compareTo(a.distance),

        RunnerSort.distanceAscending => a.distance.compareTo(b.distance),

        RunnerSort.idAscending => a.deviceId.compareTo(b.deviceId),

        RunnerSort.idDescending => b.deviceId.compareTo(a.deviceId),
      };

      if (comparison == 0) {
        return a.deviceId.compareTo(b.deviceId);
      }

      return comparison;
    });

    final healthCounts = <HealthStatus, int>{
      for (final status in HealthStatus.values) status: 0,
    };

    for (final runner in runners) {
      final status = runner.health.status;

      healthCounts[status] = healthCounts[status]! + 1;
    }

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
            onPressed: _restarting ? null : _restartMonitoring,
            icon: const Icon(Icons.restart_alt),
            tooltip: 'Restart monitoring',
          ),
          IconButton(
            onPressed: _restarting ? null : _openNotificationSettings,
            icon: Icon(_notificationIcon),
            tooltip: 'Notification settings',
            color: _controller.alerts.mode == AlertMode.disabled
                ? Colors.white38
                : AppTheme.primary,
          ),
          IconButton(
            onPressed: _restarting ? null : _logout,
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
                  Icon(
                    Icons.circle,
                    size: 8,
                    color: _controller.isConnected
                        ? AppTheme.normal
                        : AppTheme.unknown,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _restarting
                        ? 'Restarting monitoring...'
                        : _controller.connectionStatus,
                    style: TextStyle(
                      color: _controller.isConnected
                          ? AppTheme.normal
                          : AppTheme.unknown,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_controller.store.runnerCount} runners',
                    style: const TextStyle(color: Colors.white54),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              HealthSummary(
                normal: healthCounts[HealthStatus.normal]!,
                warning: healthCounts[HealthStatus.warning]!,
                emergency: healthCounts[HealthStatus.emergency]!,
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
                'of ${_controller.store.runnerCount} runners',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: visibleRunners.isEmpty
                    ? Center(
                        child: Text(
                          runners.isEmpty
                              ? 'Waiting for runner data...'
                              : 'No runners match this filter.',
                          style: const TextStyle(color: Colors.white54),
                        ),
                      )
                    : ListView.builder(
                        itemCount: visibleRunners.length,
                        itemBuilder: (context, index) {
                          final runner = visibleRunners[index];

                          return RunnerTile(
                            key: ValueKey(runner.deviceId),
                            deviceId: runner.deviceId,
                            distanceKm: runner.distanceKm,
                            heartRate: runner.heartRate,
                            breathRate: runner.breathRate,
                            status: runner.health.status,
                            onTap: () => _openRunner(runner.deviceId),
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
